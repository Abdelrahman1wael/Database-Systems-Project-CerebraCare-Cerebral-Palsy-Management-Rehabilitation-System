-- ============================================================================
-- View: Comprehensive Patient Medical Summary
-- File: 04_views/01_vw_patient_medical_summary.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE OR REPLACE VIEW vw_patient_medical_summary AS
SELECT
    p.patient_id,
    p.mrn,
    p.full_name AS patient_name,
    EXTRACT(YEAR FROM AGE(CURRENT_DATE, p.date_of_birth))::INT AS age_years,
    p.gender,
    p.cp_type,
    p.topographical_distribution,
    p.current_gmfcs_level,
    p.mobility_level,
    g.full_name AS primary_guardian,
    g.phone AS guardian_phone,
    d.diagnosis_name AS primary_diagnosis,
    tp.title AS active_treatment_plan,
    COUNT(DISTINCT rs.session_id) AS total_sessions_completed
FROM patients p
LEFT JOIN patient_guardians pg ON pg.patient_id = p.patient_id AND pg.is_primary_contact = TRUE
LEFT JOIN guardians g ON g.guardian_id = pg.guardian_id
LEFT JOIN diagnoses d ON d.patient_id = p.patient_id AND d.is_primary = TRUE
LEFT JOIN treatment_plans tp ON tp.patient_id = p.patient_id AND tp.status = 'Active'
LEFT JOIN rehabilitation_sessions rs ON rs.patient_id = p.patient_id AND rs.session_status IN ('Present', 'Completed')
GROUP BY
    p.patient_id, p.mrn, p.full_name, p.date_of_birth, p.gender,
    p.cp_type, p.topographical_distribution, p.current_gmfcs_level,
    p.mobility_level, g.full_name, g.phone, d.diagnosis_name, tp.title;
