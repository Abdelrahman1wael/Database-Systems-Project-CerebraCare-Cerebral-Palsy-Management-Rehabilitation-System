-- ============================================================================
-- Trigger: Prevent Appointment Double-Booking (Doctor, Therapist, or Patient)
-- File: 02_triggers/02_appointments.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE OR REPLACE FUNCTION fn_prevent_appointment_overlap()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status IN ('Scheduled', 'Confirmed') THEN
        IF NEW.doctor_id IS NOT NULL AND EXISTS (
            SELECT 1 FROM appointments a
            WHERE a.appointment_id <> COALESCE(NEW.appointment_id, -1)
              AND a.doctor_id = NEW.doctor_id
              AND a.status IN ('Scheduled', 'Confirmed')
              AND (NEW.scheduled_start, NEW.scheduled_end) OVERLAPS (a.scheduled_start, a.scheduled_end)
        ) THEN
            RAISE EXCEPTION 'Scheduling conflict: Doctor (ID %) already has an appointment during this time slot.', NEW.doctor_id;
        END IF;

        IF NEW.therapist_id IS NOT NULL AND EXISTS (
            SELECT 1 FROM appointments a
            WHERE a.appointment_id <> COALESCE(NEW.appointment_id, -1)
              AND a.therapist_id = NEW.therapist_id
              AND a.status IN ('Scheduled', 'Confirmed')
              AND (NEW.scheduled_start, NEW.scheduled_end) OVERLAPS (a.scheduled_start, a.scheduled_end)
        ) THEN
            RAISE EXCEPTION 'Scheduling conflict: Therapist (ID %) already has an appointment during this time slot.', NEW.therapist_id;
        END IF;

        IF EXISTS (
            SELECT 1 FROM appointments a
            WHERE a.appointment_id <> COALESCE(NEW.appointment_id, -1)
              AND a.patient_id = NEW.patient_id
              AND a.status IN ('Scheduled', 'Confirmed')
              AND (NEW.scheduled_start, NEW.scheduled_end) OVERLAPS (a.scheduled_start, a.scheduled_end)
        ) THEN
            RAISE EXCEPTION 'Scheduling conflict: Patient (ID %) already has an overlapping appointment.', NEW.patient_id;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_prevent_appointment_overlap
    BEFORE INSERT OR UPDATE ON appointments
    FOR EACH ROW EXECUTE FUNCTION fn_prevent_appointment_overlap();
