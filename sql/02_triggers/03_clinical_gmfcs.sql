-- ============================================================================
-- Trigger: Sync latest GMFCS level to patients table
-- File: 02_triggers/03_clinical_gmfcs.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE OR REPLACE FUNCTION fn_sync_patient_gmfcs()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE patients
    SET current_gmfcs_level = NEW.gmfcs_level
    WHERE patient_id = NEW.patient_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_sync_patient_gmfcs
    AFTER INSERT ON gmfcs_assessments
    FOR EACH ROW EXECUTE FUNCTION fn_sync_patient_gmfcs();
