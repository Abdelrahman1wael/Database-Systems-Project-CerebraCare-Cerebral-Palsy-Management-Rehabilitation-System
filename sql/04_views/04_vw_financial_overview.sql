-- ============================================================================
-- View: Financial Overview Per Patient
-- File: 04_views/04_vw_financial_overview.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE OR REPLACE VIEW vw_financial_overview AS
SELECT
    p.patient_id,
    p.mrn,
    p.full_name AS patient_name,
    COUNT(i.invoice_id) AS total_invoices,
    COALESCE(SUM(i.total_amount), 0.00) AS total_billed,
    COALESCE(SUM(i.aid_covered_amount), 0.00) AS total_aid_covered,
    COALESCE(SUM(i.paid_amount), 0.00) AS total_paid,
    COALESCE(SUM(i.balance_due), 0.00) AS total_outstanding_balance
FROM patients p
LEFT JOIN invoices i ON i.patient_id = p.patient_id
GROUP BY p.patient_id, p.mrn, p.full_name;
