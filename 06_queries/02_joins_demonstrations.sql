-- ============================================================================
-- Query Suite 02: SQL JOIN Demonstrations (INNER, LEFT, RIGHT)
-- File: 06_queries/02_joins_demonstrations.sql
-- ============================================================================

SET search_path TO cerebracare, public;

-- INNER JOIN: Patient rehabilitation session history with therapist & plan
SELECT
    p.patient_id, p.full_name AS patient_name,
    tp.title AS treatment_plan, rs.session_date,
    t.full_name AS therapist_name, rs.session_status, rs.duration_minutes
FROM patients p
INNER JOIN rehabilitation_sessions rs ON p.patient_id = rs.patient_id
INNER JOIN treatment_plans tp ON rs.plan_id = tp.plan_id
INNER JOIN therapists t ON rs.therapist_id = t.therapist_id
ORDER BY rs.session_date DESC;

-- LEFT JOIN: Find patients who have NO scheduled or past appointments
SELECT p.patient_id, p.mrn, p.full_name, p.current_gmfcs_level
FROM patients p
LEFT JOIN appointments a ON p.patient_id = a.patient_id
WHERE a.appointment_id IS NULL;

-- RIGHT JOIN: All therapists and their conducted sessions (including 0-session therapists)
SELECT
    t.therapist_id, t.full_name AS therapist_name, t.therapy_specialty,
    COUNT(rs.session_id) AS total_sessions_conducted,
    COALESCE(SUM(rs.duration_minutes), 0) AS total_minutes_delivered
FROM rehabilitation_sessions rs
RIGHT JOIN therapists t ON rs.therapist_id = t.therapist_id
GROUP BY t.therapist_id, t.full_name, t.therapy_specialty
ORDER BY total_sessions_conducted DESC;
