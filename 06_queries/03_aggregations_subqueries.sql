-- ============================================================================
-- Query Suite 03: Aggregations, GROUP BY, HAVING & Subqueries
-- File: 06_queries/03_aggregations_subqueries.sql
-- ============================================================================

SET search_path TO cerebracare, public;

-- GROUP BY + HAVING: Find patients with >= 5 progress records & compute stats
SELECT
    p.patient_id, p.full_name,
    COUNT(pr.progress_id) AS total_records,
    ROUND(AVG(pr.progress_score), 2) AS avg_progress_score,
    MIN(pr.progress_score) AS min_score,
    MAX(pr.progress_score) AS max_score
FROM patients p
JOIN progress_records pr ON pr.patient_id = p.patient_id
GROUP BY p.patient_id, p.full_name
HAVING COUNT(pr.progress_id) >= 5;

-- Subquery: Find patients with outstanding unpaid balances
SELECT
    p.patient_id, p.mrn, p.full_name,
    (
        SELECT SUM(i.balance_due)
        FROM invoices i
        WHERE i.patient_id = p.patient_id AND i.balance_due > 0
    ) AS outstanding_balance
FROM patients p
WHERE p.patient_id IN (
    SELECT DISTINCT patient_id FROM invoices WHERE balance_due > 0
);

-- Financial Assistance & Donation Utilization Summary
SELECT
    d.donor_name, d.donor_type,
    d.amount AS initial_donation, d.remaining_funds,
    (d.amount - d.remaining_funds) AS funds_allocated,
    COUNT(fa.assistance_id) AS applications_funded
FROM donations d
LEFT JOIN financial_assistance fa
       ON fa.donation_id = d.donation_id AND fa.status IN ('Approved', 'Disbursed')
GROUP BY d.donation_id, d.donor_name, d.donor_type, d.amount, d.remaining_funds;
