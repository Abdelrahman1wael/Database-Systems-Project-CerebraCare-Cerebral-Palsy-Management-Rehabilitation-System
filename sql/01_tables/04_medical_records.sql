-- ============================================================================
-- Module 4: Medical Records & Assessment
-- File: 01_tables/04_medical_records.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE TABLE medical_histories (
    history_id       SERIAL PRIMARY KEY,
    patient_id       INT NOT NULL REFERENCES patients(patient_id) ON DELETE CASCADE,
    recorded_by      INT REFERENCES doctors(doctor_id) ON DELETE SET NULL,
    birth_history    TEXT,
    surgical_history TEXT,
    allergies        TEXT,
    medications      TEXT,
    family_history   TEXT,
    notes            TEXT,
    recorded_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE diagnoses (
    diagnosis_id   SERIAL PRIMARY KEY,
    patient_id     INT NOT NULL REFERENCES patients(patient_id) ON DELETE CASCADE,
    doctor_id      INT NOT NULL REFERENCES doctors(doctor_id) ON DELETE RESTRICT,
    icd10_code     VARCHAR(20),
    diagnosis_name VARCHAR(180) NOT NULL,
    severity       VARCHAR(40) CHECK (severity IN ('Mild', 'Moderate', 'Severe')),
    diagnosis_date DATE NOT NULL DEFAULT CURRENT_DATE,
    is_primary     BOOLEAN NOT NULL DEFAULT FALSE,
    clinical_notes TEXT
);

CREATE TABLE assessments (
    assessment_id      SERIAL PRIMARY KEY,
    patient_id         INT NOT NULL REFERENCES patients(patient_id) ON DELETE CASCADE,
    doctor_id          INT REFERENCES doctors(doctor_id) ON DELETE SET NULL,
    therapist_id       INT REFERENCES therapists(therapist_id) ON DELETE SET NULL,
    assessment_date    DATE NOT NULL DEFAULT CURRENT_DATE,
    assessment_type    VARCHAR(80) NOT NULL,
    numeric_score      NUMERIC(6,2) CHECK (numeric_score >= 0),
    max_possible_score NUMERIC(6,2) CHECK (max_possible_score > 0),
    clinical_findings  TEXT NOT NULL,
    recommendations    TEXT,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CHECK (doctor_id IS NOT NULL OR therapist_id IS NOT NULL)
);

CREATE TABLE gmfcs_assessments (
    gmfcs_id        SERIAL PRIMARY KEY,
    patient_id      INT NOT NULL REFERENCES patients(patient_id) ON DELETE CASCADE,
    assessed_by_doc INT REFERENCES doctors(doctor_id) ON DELETE SET NULL,
    assessed_by_thp INT REFERENCES therapists(therapist_id) ON DELETE SET NULL,
    gmfcs_level     SMALLINT NOT NULL CHECK (gmfcs_level BETWEEN 1 AND 5),
    assessment_date DATE NOT NULL DEFAULT CURRENT_DATE,
    mobility_notes  TEXT NOT NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CHECK (assessed_by_doc IS NOT NULL OR assessed_by_thp IS NOT NULL)
);

CREATE TABLE medical_documents (
    document_id             SERIAL PRIMARY KEY,
    patient_id              INT NOT NULL REFERENCES patients(patient_id) ON DELETE CASCADE,
    uploaded_by             INT REFERENCES users(user_id) ON DELETE SET NULL,
    document_title          VARCHAR(180) NOT NULL,
    report_type             report_type_enum NOT NULL,
    file_url                TEXT NOT NULL,
    summary_notes           TEXT,
    document_date           DATE NOT NULL DEFAULT CURRENT_DATE,
    is_shared_with_guardian BOOLEAN NOT NULL DEFAULT TRUE,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
