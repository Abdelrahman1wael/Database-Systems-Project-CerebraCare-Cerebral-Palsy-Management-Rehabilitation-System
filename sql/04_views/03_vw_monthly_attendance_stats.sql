-- ============================================================================
-- View: Monthly Therapy Attendance & Duration Analytics
-- File: 04_views/03_vw_monthly_attendance_stats.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE OR REPLACE VIEW vw_monthly_attendance_stats AS
SELECT
    DATE_TRUNC('month', session_date)::DATE AS month_start,
    COUNT(*) AS total_sessions,
    COUNT(*) FILTER (WHERE session_status IN ('Present', 'Completed', 'Late')) AS attended_sessions,
    COUNT(*) FILTER (WHERE session_status = 'Absent') AS absent_sessions,
    COUNT(*) FILTER (WHERE session_status = 'Excused') AS excused_sessions,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE session_status IN ('Present', 'Completed', 'Late')) / NULLIF(COUNT(*), 0),
        2
    ) AS attendance_rate_pct,
    ROUND(AVG(duration_minutes) FILTER (WHERE duration_minutes > 0), 1) AS avg_session_minutes
FROM rehabilitation_sessions
GROUP BY DATE_TRUNC('month', session_date)
ORDER BY month_start DESC;
