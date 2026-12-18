-- ============================================================================
-- Stored Procedure: Process Payment Safely (Row-Locked Transaction)
-- File: 03_procedures/03_sp_process_payment.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE OR REPLACE PROCEDURE sp_process_payment(
    IN p_invoice_id INT,
    IN p_amount NUMERIC(10,2),
    IN p_method payment_method_enum,
    IN p_reference VARCHAR(80),
    IN p_recorded_by INT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_balance          NUMERIC(10,2);
    v_status           invoice_status_enum;
    v_patient_id       INT;
    v_inv_num          VARCHAR(40);
    v_guardian_user_id INT;
BEGIN
    SELECT balance_due, status, patient_id, invoice_number
    INTO v_balance, v_status, v_patient_id, v_inv_num
    FROM invoices
    WHERE invoice_id = p_invoice_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Invoice ID % not found.', p_invoice_id;
    END IF;

    IF v_status IN ('Paid', 'Waived') THEN
        RAISE EXCEPTION 'Invoice % is already %.', v_inv_num, v_status;
    END IF;

    IF p_amount <= 0 OR p_amount > v_balance THEN
        RAISE EXCEPTION 'Invalid payment amount ($%). Remaining balance is $%.', p_amount, v_balance;
    END IF;

    INSERT INTO payments (invoice_id, amount, payment_method, reference_number, recorded_by)
    VALUES (p_invoice_id, p_amount, p_method, p_reference, p_recorded_by);

    SELECT g.user_id INTO v_guardian_user_id
    FROM patient_guardians pg
    JOIN guardians g ON g.guardian_id = pg.guardian_id
    WHERE pg.patient_id = v_patient_id AND pg.is_primary_contact = TRUE
    LIMIT 1;

    IF v_guardian_user_id IS NOT NULL THEN
        INSERT INTO notifications (user_id, notification_type, title, message)
        VALUES (
            v_guardian_user_id,
            'Billing Alert',
            'Payment Received for ' || v_inv_num,
            'Payment of $' || p_amount || ' via ' || p_method || ' has been recorded.'
        );
    END IF;
END;
$$;
