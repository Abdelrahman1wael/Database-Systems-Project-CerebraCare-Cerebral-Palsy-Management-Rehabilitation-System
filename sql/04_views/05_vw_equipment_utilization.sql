-- ============================================================================
-- View: Assistive Equipment Utilization & Maintenance Cost
-- File: 04_views/05_vw_equipment_utilization.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE OR REPLACE VIEW vw_equipment_utilization AS
SELECT
    e.equipment_id,
    e.serial_number,
    e.name,
    e.category,
    e.status,
    e.unit_cost,
    p.full_name AS currently_assigned_to,
    ea.assigned_date,
    COALESCE(SUM(em.cost), 0.00) AS total_maintenance_cost,
    MAX(em.next_due_date) AS next_maintenance_due
FROM equipment e
LEFT JOIN equipment_assignments ea ON ea.equipment_id = e.equipment_id AND ea.is_active = TRUE
LEFT JOIN patients p ON p.patient_id = ea.patient_id
LEFT JOIN equipment_maintenance em ON em.equipment_id = e.equipment_id
GROUP BY e.equipment_id, e.serial_number, e.name, e.category, e.status, e.unit_cost, p.full_name, ea.assigned_date;
