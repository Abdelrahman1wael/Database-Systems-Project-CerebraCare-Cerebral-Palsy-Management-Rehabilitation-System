-- ============================================================================
-- View: Daily Clinic Appointment Schedule
-- File: 04_views/02_vw_daily_schedule.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE OR REPLACE VIEW vw_daily_schedule AS
SELECT
    a.appointment_id,
    a.scheduled_start::DATE AS appointment_date,
    a.scheduled_start,
    a.scheduled_end,
    a.appointment_type,
    a.status,
    a.room_number,
    p.mrn,
    p.full_name AS patient_name,
    p.current_gmfcs_level,
    COALESCE(doc.full_name, thp.full_name) AS provider_name,
    CASE WHEN doc.doctor_id IS NOT NULL THEN 'Doctor' ELSE 'Therapist' END AS provider_role
FROM appointments a
JOIN patients p ON p.patient_id = a.patient_id
LEFT JOIN doctors doc ON doc.doctor_id = a.doctor_id
LEFT JOIN therapists thp ON thp.therapist_id = a.therapist_id
ORDER BY a.scheduled_start;
