-- ============================================================================
-- Query Suite 01: CRUD Operations & Stored Procedures
-- File: 06_queries/01_crud_operations.sql
-- ============================================================================

SET search_path TO cerebracare, public;

-- CREATE (via Stored Procedure): Register a new patient + guardian + medical history
CALL sp_register_patient_with_guardian(
    'MRN-2026-006', 'Sophia Patel', '2021-03-12', 'Female',
    'Spastic', 'Hemiplegia', 2::SMALLINT, 'Independent',
    'Priya Patel', 'Mother', '+1-555-0299', 'priya.patel@example.com',
    '905 Pinecrest Rd, Springfield',
    'Full term; normal delivery; mild right-sided hemiparesis noticed at 8 months',
    NULL, NULL
);

-- READ: Retrieve patient profile with primary guardian and diagnosis
SELECT
    p.patient_id, p.mrn, p.full_name,
    EXTRACT(YEAR FROM AGE(CURRENT_DATE, p.date_of_birth))::INT AS age,
    p.cp_type, p.current_gmfcs_level,
    g.full_name AS guardian_name, g.phone AS guardian_phone,
    d.diagnosis_name
FROM patients p
JOIN patient_guardians pg ON pg.patient_id = p.patient_id AND pg.is_primary_contact = TRUE
JOIN guardians g ON g.guardian_id = pg.guardian_id
LEFT JOIN diagnoses d ON d.patient_id = p.patient_id AND d.is_primary = TRUE
WHERE p.is_active = TRUE;

-- UPDATE: Update patient mobility level (automatically logged in audit_logs)
UPDATE patients SET mobility_level = 'Independent' WHERE mrn = 'MRN-2026-001';

-- DELETE / Soft-Delete: Cancel an appointment with reason
UPDATE appointments
SET status = 'Cancelled', cancellation_reason = 'Guardian requested reschedule due to school event'
WHERE appointment_id = 10;

-- Recommend exercises from library based on patient's current GMFCS level
SELECT
    p.full_name AS patient_name, p.current_gmfcs_level,
    e.exercise_id, e.name AS recommended_exercise,
    e.therapy_type, e.difficulty_level, e.default_sets, e.default_reps
FROM patients p
JOIN exercises e ON p.current_gmfcs_level BETWEEN e.target_gmfcs_min AND e.target_gmfcs_max
WHERE p.patient_id = 1 AND e.is_active = TRUE
ORDER BY e.therapy_type, e.difficulty_level;
