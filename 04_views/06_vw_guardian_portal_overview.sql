-- ============================================================================
-- View: Parent & Guardian Portal Overview
-- File: 04_views/06_vw_guardian_portal_overview.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE OR REPLACE VIEW vw_guardian_portal_overview AS
SELECT
    g.guardian_id,
    g.full_name AS guardian_name,
    p.patient_id,
    p.full_name AS patient_name,
    p.current_gmfcs_level,
    tp.title AS active_plan_title,
    (
        SELECT pr.progress_score
        FROM progress_records pr
        WHERE pr.patient_id = p.patient_id
        ORDER BY pr.record_date DESC, pr.progress_id DESC
        LIMIT 1
    ) AS latest_progress_score,
    (
        SELECT MIN(a.scheduled_start)
        FROM appointments a
        WHERE a.patient_id = p.patient_id
          AND a.status IN ('Scheduled', 'Confirmed')
          AND a.scheduled_start >= NOW()
    ) AS next_appointment_at
FROM guardians g
JOIN patient_guardians pg ON pg.guardian_id = g.guardian_id
JOIN patients p ON p.patient_id = pg.patient_id
LEFT JOIN treatment_plans tp ON tp.patient_id = p.patient_id AND tp.status = 'Active';
