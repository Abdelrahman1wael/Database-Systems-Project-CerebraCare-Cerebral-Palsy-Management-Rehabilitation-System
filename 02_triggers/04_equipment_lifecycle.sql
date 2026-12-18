-- ============================================================================
-- Trigger: Equipment Availability Lifecycle
-- File: 02_triggers/04_equipment_lifecycle.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE OR REPLACE FUNCTION fn_equipment_assignment_status()
RETURNS TRIGGER AS $$
DECLARE
    v_current_status equipment_status_enum;
BEGIN
    IF TG_OP = 'INSERT' AND NEW.is_active = TRUE THEN
        SELECT status INTO v_current_status
        FROM equipment
        WHERE equipment_id = NEW.equipment_id
        FOR UPDATE;

        IF v_current_status <> 'Available' THEN
            RAISE EXCEPTION 'Equipment (ID %) is currently %, and cannot be assigned.', NEW.equipment_id, v_current_status;
        END IF;

        UPDATE equipment
        SET status = 'Assigned'
        WHERE equipment_id = NEW.equipment_id;

    ELSIF TG_OP = 'UPDATE' THEN
        IF OLD.is_active = TRUE AND (NEW.is_active = FALSE OR NEW.actual_return_date IS NOT NULL) THEN
            NEW.is_active := FALSE;
            IF NEW.actual_return_date IS NULL THEN
                NEW.actual_return_date := CURRENT_DATE;
            END IF;

            UPDATE equipment
            SET status = 'Available'
            WHERE equipment_id = NEW.equipment_id
              AND status = 'Assigned';
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_equipment_assignment_status
    BEFORE INSERT OR UPDATE ON equipment_assignments
    FOR EACH ROW EXECUTE FUNCTION fn_equipment_assignment_status();
