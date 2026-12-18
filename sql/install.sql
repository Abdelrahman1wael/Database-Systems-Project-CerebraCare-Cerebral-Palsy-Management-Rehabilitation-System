-- ============================================================================
-- CerebraCare (CP-RMS) Master Installation Script
-- Usage: psql -d cerebracare_db -f sql/install.sql
-- ============================================================================

\echo '=== [1/6] Initializing Schema & Domain ENUMs ==='
\i sql/00_init/01_schema_init.sql
\i sql/00_init/02_enums.sql

\echo '=== [2/6] Creating Tables & Indexes ==='
\i sql/01_tables/01_security_roles.sql
\i sql/01_tables/02_patients_guardians.sql
\i sql/01_tables/03_staff_schedules.sql
\i sql/01_tables/04_medical_records.sql
\i sql/01_tables/05_exercises.sql
\i sql/01_tables/06_rehab_appointments.sql
\i sql/01_tables/07_equipment.sql
\i sql/01_tables/08_billing_aid.sql
\i sql/01_tables/09_portal_notifications.sql
\i sql/01_tables/10_indexes.sql

\echo '=== [3/6] Installing Triggers ==='
\i sql/02_triggers/01_timestamps.sql
\i sql/02_triggers/02_appointments.sql
\i sql/02_triggers/03_clinical_gmfcs.sql
\i sql/02_triggers/04_equipment_lifecycle.sql
\i sql/02_triggers/05_billing_aid.sql
\i sql/02_triggers/06_audit_logging.sql

\echo '=== [4/6] Installing Stored Procedures ==='
\i sql/03_procedures/01_sp_register_patient.sql
\i sql/03_procedures/02_sp_create_invoice.sql
\i sql/03_procedures/03_sp_process_payment.sql

\echo '=== [5/6] Creating Reporting & Portal Views ==='
\i sql/04_views/01_vw_patient_medical_summary.sql
\i sql/04_views/02_vw_daily_schedule.sql
\i sql/04_views/03_vw_monthly_attendance_stats.sql
\i sql/04_views/04_vw_financial_overview.sql
\i sql/04_views/05_vw_equipment_utilization.sql
\i sql/04_views/06_vw_guardian_portal_overview.sql

\echo '=== [6/6] Loading Seed Data ==='
\i sql/05_seeds/01_seed_security_staff.sql
\i sql/05_seeds/02_seed_patients_records.sql
\i sql/05_seeds/03_seed_rehab_exercises.sql
\i sql/05_seeds/04_seed_equipment_billing_portal.sql

\echo '=== CerebraCare Database Installation Complete ==='
