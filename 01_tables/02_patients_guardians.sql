-- ============================================================================
-- Module 1: Patient Management System
-- File: 01_tables/02_patients_guardians.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE TABLE patients (
    patient_id                 SERIAL PRIMARY KEY,
    mrn                        VARCHAR(30) NOT NULL UNIQUE,
    full_name                  VARCHAR(120) NOT NULL,
    date_of_birth              DATE NOT NULL CHECK (date_of_birth <= CURRENT_DATE),
    gender                     VARCHAR(20) NOT NULL CHECK (gender IN ('Male', 'Female', 'Other')),
    cp_type                    cp_type_enum NOT NULL,
    topographical_distribution cp_distribution_enum NOT NULL,
    current_gmfcs_level        SMALLINT NOT NULL CHECK (current_gmfcs_level BETWEEN 1 AND 5),
    mobility_level             mobility_level_enum NOT NULL,
    qr_code_token              VARCHAR(100) UNIQUE,
    is_active                  BOOLEAN NOT NULL DEFAULT TRUE,
    created_at                 TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at                 TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE guardians (
    guardian_id             SERIAL PRIMARY KEY,
    user_id                 INT UNIQUE REFERENCES users(user_id) ON DELETE SET NULL,
    full_name               VARCHAR(120) NOT NULL,
    relationship_to_patient VARCHAR(40) NOT NULL,
    phone                   VARCHAR(30) NOT NULL,
    email                   VARCHAR(150),
    address                 TEXT NOT NULL,
    emergency_contact_phone VARCHAR(30),
    created_at              TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE patient_guardians (
    patient_id         INT NOT NULL REFERENCES patients(patient_id) ON DELETE CASCADE,
    guardian_id        INT NOT NULL REFERENCES guardians(guardian_id) ON DELETE CASCADE,
    is_primary_contact BOOLEAN NOT NULL DEFAULT FALSE,
    legal_custody      BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (patient_id, guardian_id)
);
