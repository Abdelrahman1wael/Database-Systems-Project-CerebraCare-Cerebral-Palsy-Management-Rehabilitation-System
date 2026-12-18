-- ============================================================================
-- Module 5: Assistive Equipment Management
-- File: 01_tables/07_equipment.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE TABLE equipment (
    equipment_id    SERIAL PRIMARY KEY,
    serial_number   VARCHAR(60) NOT NULL UNIQUE,
    name            VARCHAR(120) NOT NULL,
    category        equipment_category_enum NOT NULL,
    size_spec       VARCHAR(50),
    purchase_date   DATE NOT NULL,
    unit_cost       NUMERIC(10,2) NOT NULL CHECK (unit_cost >= 0),
    status          equipment_status_enum NOT NULL DEFAULT 'Available',
    condition_notes TEXT
);

CREATE TABLE equipment_assignments (
    assignment_id        SERIAL PRIMARY KEY,
    equipment_id         INT NOT NULL REFERENCES equipment(equipment_id) ON DELETE RESTRICT,
    patient_id           INT NOT NULL REFERENCES patients(patient_id) ON DELETE CASCADE,
    assigned_by_thp      INT REFERENCES therapists(therapist_id) ON DELETE SET NULL,
    assigned_by_doc      INT REFERENCES doctors(doctor_id) ON DELETE SET NULL,
    assigned_date        DATE NOT NULL DEFAULT CURRENT_DATE,
    expected_return_date DATE,
    actual_return_date   DATE,
    fitting_notes        TEXT,
    is_active            BOOLEAN NOT NULL DEFAULT TRUE,
    CHECK (actual_return_date IS NULL OR actual_return_date >= assigned_date)
);

CREATE TABLE equipment_maintenance (
    maintenance_id   SERIAL PRIMARY KEY,
    equipment_id     INT NOT NULL REFERENCES equipment(equipment_id) ON DELETE CASCADE,
    maintenance_date DATE NOT NULL DEFAULT CURRENT_DATE,
    maintenance_type maintenance_type_enum NOT NULL,
    cost             NUMERIC(10,2) NOT NULL DEFAULT 0.00 CHECK (cost >= 0),
    performed_by     VARCHAR(120) NOT NULL,
    next_due_date    DATE,
    notes            TEXT
);
