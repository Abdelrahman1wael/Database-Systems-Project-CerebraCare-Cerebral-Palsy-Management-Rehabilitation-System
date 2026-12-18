-- ============================================================================
-- Stored Procedure: Create Invoice & Notify Primary Guardian
-- File: 03_procedures/02_sp_create_invoice.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE OR REPLACE PROCEDURE sp_create_invoice(
    IN p_patient_id INT,
    IN p_appointment_id INT,
    IN p_total_amount NUMERIC(10,2),
    IN p_due_days INT,
    IN p_description TEXT,
    OUT out_invoice_id INT,
    OUT out_invoice_number VARCHAR(40)
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_guardian_user_id INT;
BEGIN
    out_invoice_number := 'INV-' || TO_CHAR(NOW(), 'YYYYMMDD') || '-' || LPAD((FLOOR(RANDOM() * 9000 + 1000))::TEXT, 4, '0');

    INSERT INTO invoices (
        invoice_number, patient_id, appointment_id,
        issue_date, due_date, total_amount, description
    ) VALUES (
        out_invoice_number, p_patient_id, p_appointment_id,
        CURRENT_DATE, CURRENT_DATE + p_due_days, p_total_amount, p_description
    )
    RETURNING invoice_id INTO out_invoice_id;

    SELECT g.user_id INTO v_guardian_user_id
    FROM patient_guardians pg
    JOIN guardians g ON g.guardian_id = pg.guardian_id
    WHERE pg.patient_id = p_patient_id AND pg.is_primary_contact = TRUE
    LIMIT 1;

    IF v_guardian_user_id IS NOT NULL THEN
        INSERT INTO notifications (user_id, notification_type, title, message)
        VALUES (
            v_guardian_user_id,
            'Billing Alert',
            'New Invoice Issued: ' || out_invoice_number,
            'An invoice of $' || p_total_amount || ' has been issued for: ' || p_description
        );
    END IF;
END;
$$;
