-- ============================================================================
-- Query Suite 04: Advanced Analytics (CTEs, Window Functions & Views)
-- File: 06_queries/04_analytics_window_views.sql
-- ============================================================================

SET search_path TO cerebracare, public;

-- Session-by-Session Progress Delta using LAG() Window Function
SELECT
    p.full_name AS patient_name,
    pr.record_date,
    pr.progress_score,
    LAG(pr.progress_score) OVER (PARTITION BY pr.patient_id ORDER BY pr.record_date) AS previous_score,
    pr.progress_score - LAG(pr.progress_score) OVER (PARTITION BY pr.patient_id ORDER BY pr.record_date) AS score_change,
    pr.milestone_notes
FROM progress_records pr
JOIN patients p ON p.patient_id = pr.patient_id
ORDER BY p.full_name, pr.record_date;

-- GMFCS Progression Comparison (Earliest vs Latest Assessment per Patient)
WITH ranked_gmfcs AS (
    SELECT
        patient_id, gmfcs_level, assessment_date,
        ROW_NUMBER() OVER (PARTITION BY patient_id ORDER BY assessment_date ASC)  AS rn_first,
        ROW_NUMBER() OVER (PARTITION BY patient_id ORDER BY assessment_date DESC) AS rn_last
    FROM gmfcs_assessments
)
SELECT
    p.mrn, p.full_name,
    f.gmfcs_level AS initial_gmfcs, f.assessment_date AS initial_date,
    l.gmfcs_level AS latest_gmfcs,  l.assessment_date AS latest_date,
    (f.gmfcs_level - l.gmfcs_level) AS gmfcs_levels_improved
FROM patients p
JOIN ranked_gmfcs f ON f.patient_id = p.patient_id AND f.rn_first = 1
JOIN ranked_gmfcs l ON l.patient_id = p.patient_id AND l.rn_last = 1
ORDER BY gmfcs_levels_improved DESC;

-- Pre-built Reporting Views
SELECT * FROM vw_patient_medical_summary;
SELECT * FROM vw_daily_schedule;
SELECT * FROM vw_monthly_attendance_stats;
SELECT * FROM vw_financial_overview;
SELECT * FROM vw_equipment_utilization;
SELECT * FROM vw_guardian_portal_overview;

-- Audit Trail Inspection
SELECT log_id, action_type, table_name, record_id, created_at
FROM audit_logs
ORDER BY created_at DESC
LIMIT 15;
