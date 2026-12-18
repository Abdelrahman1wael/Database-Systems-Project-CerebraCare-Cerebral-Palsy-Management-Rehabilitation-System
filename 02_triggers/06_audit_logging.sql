-- ============================================================================
-- Triggers: Audit Logging for Sensitive Tables
-- File: 02_triggers/06_audit_logging.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE OR REPLACE FUNCTION fn_audit_sensitive_changes()
RETURNS TRIGGER AS $$
DECLARE
    v_record_id TEXT;
BEGIN
    IF TG_OP = 'INSERT' THEN
        v_record_id := COALESCE(to_jsonb(NEW)->>'patient_id', to_jsonb(NEW)->>'invoice_id', to_jsonb(NEW)->>'user_id', to_jsonb(NEW)->>'gmfcs_id');
        INSERT INTO audit_logs (action_type, table_name, record_id, new_values)
        VALUES ('INSERT', TG_TABLE_NAME, v_record_id, to_jsonb(NEW));
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        v_record_id := COALESCE(to_jsonb(NEW)->>'patient_id', to_jsonb(NEW)->>'invoice_id', to_jsonb(NEW)->>'user_id', to_jsonb(NEW)->>'gmfcs_id');
        INSERT INTO audit_logs (action_type, table_name, record_id, old_values, new_values)
        VALUES ('UPDATE', TG_TABLE_NAME, v_record_id, to_jsonb(OLD), to_jsonb(NEW));
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        v_record_id := COALESCE(to_jsonb(OLD)->>'patient_id', to_jsonb(OLD)->>'invoice_id', to_jsonb(OLD)->>'user_id', to_jsonb(OLD)->>'gmfcs_id');
        INSERT INTO audit_logs (action_type, table_name, record_id, old_values)
        VALUES ('DELETE', TG_TABLE_NAME, v_record_id, to_jsonb(OLD));
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_audit_patients
    AFTER INSERT OR UPDATE OR DELETE ON patients
    FOR EACH ROW EXECUTE FUNCTION fn_audit_sensitive_changes();

CREATE TRIGGER trg_audit_gmfcs
    AFTER INSERT OR UPDATE OR DELETE ON gmfcs_assessments
    FOR EACH ROW EXECUTE FUNCTION fn_audit_sensitive_changes();

CREATE TRIGGER trg_audit_invoices
    AFTER INSERT OR UPDATE OR DELETE ON invoices
    FOR EACH ROW EXECUTE FUNCTION fn_audit_sensitive_changes();

CREATE TRIGGER trg_audit_users
    AFTER INSERT OR UPDATE OR DELETE ON users
    FOR EACH ROW EXECUTE FUNCTION fn_audit_sensitive_changes();
