-- ============================================================================
-- Performance Indexes
-- File: 01_tables/10_indexes.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_patients_name ON patients(full_name);
CREATE INDEX idx_patients_gmfcs ON patients(current_gmfcs_level);
CREATE INDEX idx_appointments_doctor_time ON appointments(doctor_id, scheduled_start, scheduled_end) WHERE doctor_id IS NOT NULL;
CREATE INDEX idx_appointments_therapist_time ON appointments(therapist_id, scheduled_start, scheduled_end) WHERE therapist_id IS NOT NULL;
CREATE INDEX idx_appointments_patient_time ON appointments(patient_id, scheduled_start, scheduled_end);
CREATE INDEX idx_rehab_sessions_patient_date ON rehabilitation_sessions(patient_id, session_date DESC);
CREATE INDEX idx_progress_records_patient_date ON progress_records(patient_id, record_date DESC);
CREATE INDEX idx_gmfcs_patient_date ON gmfcs_assessments(patient_id, assessment_date DESC);
CREATE INDEX idx_equipment_status ON equipment(status, category);
CREATE INDEX idx_invoices_patient_status ON invoices(patient_id, status);
CREATE INDEX idx_notifications_user_unread ON notifications(user_id, is_read, created_at DESC);
CREATE INDEX idx_audit_logs_table_created ON audit_logs(table_name, created_at DESC);
