-- ============================================================================
-- Triggers: Automated Invoice Settlement & Financial Assistance Deduction
-- File: 02_triggers/05_billing_aid.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE OR REPLACE FUNCTION fn_recalculate_invoice_payments()
RETURNS TRIGGER AS $$
DECLARE
    v_invoice_id INT;
    v_total_paid NUMERIC(10,2);
    v_total_amt  NUMERIC(10,2);
    v_aid_amt    NUMERIC(10,2);
BEGIN
    v_invoice_id := COALESCE(NEW.invoice_id, OLD.invoice_id);

    SELECT COALESCE(SUM(amount), 0.00)
    INTO v_total_paid
    FROM payments
    WHERE invoice_id = v_invoice_id;

    SELECT total_amount, aid_covered_amount
    INTO v_total_amt, v_aid_amt
    FROM invoices
    WHERE invoice_id = v_invoice_id;

    UPDATE invoices
    SET paid_amount = v_total_paid,
        status = CASE
            WHEN status = 'Waived' THEN 'Waived'::invoice_status_enum
            WHEN (v_total_amt - v_aid_amt - v_total_paid) <= 0 THEN 'Paid'::invoice_status_enum
            WHEN v_total_paid > 0 OR v_aid_amt > 0 THEN 'Partially Paid'::invoice_status_enum
            WHEN due_date < CURRENT_DATE THEN 'Overdue'::invoice_status_enum
            ELSE 'Pending'::invoice_status_enum
        END
    WHERE invoice_id = v_invoice_id;

    RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_recalculate_invoice_payments
    AFTER INSERT OR UPDATE OR DELETE ON payments
    FOR EACH ROW EXECUTE FUNCTION fn_recalculate_invoice_payments();

CREATE OR REPLACE FUNCTION fn_apply_financial_assistance()
RETURNS TRIGGER AS $$
DECLARE
    v_remaining NUMERIC(12,2);
BEGIN
    IF (TG_OP = 'INSERT' AND NEW.status IN ('Approved', 'Disbursed'))
       OR (TG_OP = 'UPDATE' AND OLD.status NOT IN ('Approved', 'Disbursed') AND NEW.status IN ('Approved', 'Disbursed')) THEN

        IF NEW.approved_amount <= 0 THEN
            RAISE EXCEPTION 'Approved amount must be greater than 0 when approving financial assistance.';
        END IF;

        IF NEW.donation_id IS NOT NULL THEN
            SELECT remaining_funds INTO v_remaining
            FROM donations
            WHERE donation_id = NEW.donation_id
            FOR UPDATE;

            IF v_remaining < NEW.approved_amount THEN
                RAISE EXCEPTION 'Insufficient remaining funds (%) in donation ID %.', v_remaining, NEW.donation_id;
            END IF;

            UPDATE donations
            SET remaining_funds = remaining_funds - NEW.approved_amount
            WHERE donation_id = NEW.donation_id;
        END IF;

        IF NEW.invoice_id IS NOT NULL THEN
            UPDATE invoices
            SET aid_covered_amount = aid_covered_amount + NEW.approved_amount,
                status = CASE
                    WHEN (total_amount - (aid_covered_amount + NEW.approved_amount) - paid_amount) <= 0 THEN 'Paid'::invoice_status_enum
                    ELSE 'Partially Paid'::invoice_status_enum
                END
            WHERE invoice_id = NEW.invoice_id;
        END IF;

        IF NEW.decision_date IS NULL THEN
            NEW.decision_date := CURRENT_DATE;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_apply_financial_assistance
    BEFORE INSERT OR UPDATE ON financial_assistance
    FOR EACH ROW EXECUTE FUNCTION fn_apply_financial_assistance();
