# CerebraCare – Integrated Cerebral Palsy Rehabilitation & Medical Management System (CP-RMS)
## Database Architecture & Design Document (PostgreSQL, 3NF)

This document defines the centralized relational database architecture for **CerebraCare**, covering all **10 interconnected modules** across **25 core tables** and **5 supporting tables** (30 tables total) in Third Normal Form (3NF).

---

## 1. Module-to-Table Mapping

| # | Module | Core & Supporting Tables |
|---|--------|--------------------------|
| 1 | **Patient Management System** | `patients`, `guardians`, `patient_guardians` |
| 2 | **Rehabilitation Session Management** | `treatment_plans`, `treatment_exercises`, `rehabilitation_sessions`, `session_exercises`, `progress_records` |
| 3 | **Therapy Exercise Library** | `exercises` (includes image, video, and animation URLs) |
| 4 | **Medical Records & Assessment** | `medical_histories`, `diagnoses`, `assessments`, `gmfcs_assessments`, `medical_documents` |
| 5 | **Assistive Equipment Management** | `equipment`, `equipment_assignments`, `equipment_maintenance` |
| 6 | **Appointment & Doctor Management** | `doctors`, `therapists`, `therapist_schedules`, `appointments` |
| 7 | **Financial Assistance & Billing** | `invoices`, `payments`, `financial_assistance`, `donations` |
| 8 | **Parent & Guardian Portal** | `notifications`, `messages` |
| 9 | **Reports & Analytics** | Views (`vw_patient_medical_summary`, `vw_monthly_attendance_stats`, `vw_financial_overview`, `vw_equipment_utilization`, `vw_guardian_portal_overview`) + `04_queries_and_analytics.sql` |
| 10 | **User Roles & Security** | `users`, `roles`, `user_roles`, `permissions`, `role_permissions`, `audit_logs` |

---

## 2. Entity-Relationship Diagram (ERD)

```mermaid
erDiagram
    USERS ||--o{ USER_ROLES : "has"
    ROLES ||--o{ USER_ROLES : "defines"
    ROLES ||--o{ ROLE_PERMISSIONS : "grants"
    PERMISSIONS ||--o{ ROLE_PERMISSIONS : "included in"
    USERS ||--o{ AUDIT_LOGS : "triggers"
    USERS ||--o| DOCTORS : "profile"
    USERS ||--o| THERAPISTS : "profile"
    USERS ||--o| GUARDIANS : "portal account"
    USERS ||--o{ NOTIFICATIONS : "receives"

    PATIENTS ||--o{ PATIENT_GUARDIANS : "cared by"
    GUARDIANS ||--o{ PATIENT_GUARDIANS : "cares for"

    PATIENTS ||--o{ MEDICAL_HISTORIES : "has"
    PATIENTS ||--o{ DIAGNOSES : "receives"
    PATIENTS ||--o{ ASSESSMENTS : "undergoes"
    PATIENTS ||--o{ GMFCS_ASSESSMENTS : "evaluated in"
    PATIENTS ||--o{ MEDICAL_DOCUMENTS : "stores"

    PATIENTS ||--o{ TREATMENT_PLANS : "follows"
    DOCTORS ||--o{ TREATMENT_PLANS : "approves"
    TREATMENT_PLANS ||--o{ TREATMENT_EXERCISES : "contains"
    EXERCISES ||--o{ TREATMENT_EXERCISES : "assigned in"

    TREATMENT_PLANS ||--o{ REHABILITATION_SESSIONS : "tracks"
    APPOINTMENTS ||--o| REHABILITATION_SESSIONS : "fulfills"
    PATIENTS ||--o{ REHABILITATION_SESSIONS : "attends"
    THERAPISTS ||--o{ REHABILITATION_SESSIONS : "conducts"
    REHABILITATION_SESSIONS ||--o{ SESSION_EXERCISES : "logs"
    EXERCISES ||--o{ SESSION_EXERCISES : "performed in"
    REHABILITATION_SESSIONS ||--o{ PROGRESS_RECORDS : "produces"

    PATIENTS ||--o{ APPOINTMENTS : "books"
    DOCTORS ||--o{ APPOINTMENTS : "attends"
    THERAPISTS ||--o{ APPOINTMENTS : "attends"
    THERAPISTS ||--o{ THERAPIST_SCHEDULES : "works"

    EQUIPMENT ||--o{ EQUIPMENT_ASSIGNMENTS : "assigned via"
    PATIENTS ||--o{ EQUIPMENT_ASSIGNMENTS : "receives"
    EQUIPMENT ||--o{ EQUIPMENT_MAINTENANCE : "serviced in"

    PATIENTS ||--o{ INVOICES : "billed in"
    INVOICES ||--o{ PAYMENTS : "settled by"
    PATIENTS ||--o{ FINANCIAL_ASSISTANCE : "requests"
    DONATIONS ||--o{ FINANCIAL_ASSISTANCE : "funds"
```

---

## 3. Normalization Verification (1NF → 2NF → 3NF)

1. **First Normal Form (1NF):**
   - Every table has an atomic primary key (`SERIAL` surrogate keys or composite PKs on junction tables `user_roles`, `role_permissions`, `patient_guardians`).
   - All attributes are scalar and atomic; repeating groups (exercises in a plan, exercises in a session, guardians of a patient) are decomposed into child/junction tables.

2. **Second Normal Form (2NF):**
   - In composite-key tables (`user_roles`, `patient_guardians`, `role_permissions`), every non-key attribute depends on the entire composite primary key.
   - Exercise definitions (`name`, `difficulty_level`, `image_url`, `video_url`, `animation_url`) reside in `exercises`, never duplicated in `treatment_exercises` or `session_exercises`.

3. **Third Normal Form (3NF):**
   - No transitive dependencies exist:
     - `patients` does not store guardian contact details (`guardians` holds them).
     - `rehabilitation_sessions` does not store therapist specialty or license (`therapists` holds them).
     - `invoices.balance_due` is a PostgreSQL `GENERATED ALWAYS AS (...) STORED` derived column, preventing update anomalies.
     - `patients.current_gmfcs_level` is synchronized via trigger (`trg_sync_patient_gmfcs`) from `gmfcs_assessments`.

---

## 4. Database-Enforced Business Rules & Automation

- **Appointment Conflict Prevention (`trg_prevent_appointment_overlap`):** Prevents double-booking for any `doctor_id`, `therapist_id`, or `patient_id` on overlapping `Scheduled`/`Confirmed` time slots.
- **GMFCS Level Synchronization (`trg_sync_patient_gmfcs`):** Automatically updates `patients.current_gmfcs_level` when a new `gmfcs_assessments` record is inserted.
- **Equipment Availability Lifecycle (`trg_equipment_assignment_status`):** Automatically transitions `equipment.status` between `'Available'` and `'Assigned'` and blocks assigning unavailable equipment.
- **Automated Invoice Settlement (`trg_recalculate_invoice_payments`):** Recalculates `invoices.paid_amount` and transitions `invoices.status` (`Pending` → `Partially Paid` → `Paid`) on any `payments` change.
- **Financial Aid Fund Deduction (`trg_apply_financial_assistance`):** Deducts approved/disbursed amounts from `donations.remaining_funds` and credits `invoices.aid_covered_amount`.
- **Audit Logging (`trg_audit_sensitive_changes`):** Automatically records `INSERT`, `UPDATE`, and `DELETE` events on `patients`, `gmfcs_assessments`, `invoices`, and `users` into `audit_logs` as JSONB snapshots.
