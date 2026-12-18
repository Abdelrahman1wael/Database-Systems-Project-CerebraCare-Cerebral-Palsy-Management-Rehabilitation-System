-- ============================================================================
-- Modules 2 & 6 (Part B): Treatment Plans, Appointments, Sessions & Progress
-- File: 01_tables/06_rehab_appointments.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE TABLE treatment_plans (
    plan_id            SERIAL PRIMARY KEY,
    patient_id         INT NOT NULL REFERENCES patients(patient_id) ON DELETE CASCADE,
    doctor_id          INT NOT NULL REFERENCES doctors(doctor_id) ON DELETE RESTRICT,
    therapist_id       INT REFERENCES therapists(therapist_id) ON DELETE SET NULL,
    title              VARCHAR(150) NOT NULL,
    goal_description   TEXT NOT NULL,
    start_date         DATE NOT NULL,
    end_date           DATE,
    frequency_per_week SMALLINT NOT NULL CHECK (frequency_per_week BETWEEN 1 AND 7),
    status             plan_status_enum NOT NULL DEFAULT 'Active',
    approved_at        TIMESTAMPTZ,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CHECK (end_date IS NULL OR end_date >= start_date)
);

CREATE TABLE treatment_exercises (
    treatment_exercise_id   SERIAL PRIMARY KEY,
    plan_id                 INT NOT NULL REFERENCES treatment_plans(plan_id) ON DELETE CASCADE,
    exercise_id             INT NOT NULL REFERENCES exercises(exercise_id) ON DELETE RESTRICT,
    target_sets             SMALLINT NOT NULL CHECK (target_sets > 0),
    target_reps             SMALLINT NOT NULL CHECK (target_reps > 0),
    target_duration_minutes SMALLINT NOT NULL CHECK (target_duration_minutes > 0),
    therapist_notes         TEXT,
    UNIQUE (plan_id, exercise_id)
);

CREATE TABLE appointments (
    appointment_id      SERIAL PRIMARY KEY,
    patient_id          INT NOT NULL REFERENCES patients(patient_id) ON DELETE CASCADE,
    doctor_id           INT REFERENCES doctors(doctor_id) ON DELETE RESTRICT,
    therapist_id        INT REFERENCES therapists(therapist_id) ON DELETE RESTRICT,
    scheduled_start     TIMESTAMPTZ NOT NULL,
    scheduled_end       TIMESTAMPTZ NOT NULL,
    appointment_type    appointment_type_enum NOT NULL,
    status              appointment_status_enum NOT NULL DEFAULT 'Scheduled',
    room_number         VARCHAR(20),
    cancellation_reason TEXT,
    notes               TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CHECK (scheduled_end > scheduled_start),
    CHECK ((doctor_id IS NOT NULL AND therapist_id IS NULL) OR (doctor_id IS NULL AND therapist_id IS NOT NULL))
);

CREATE TABLE rehabilitation_sessions (
    session_id       SERIAL PRIMARY KEY,
    appointment_id   INT UNIQUE REFERENCES appointments(appointment_id) ON DELETE SET NULL,
    plan_id          INT NOT NULL REFERENCES treatment_plans(plan_id) ON DELETE RESTRICT,
    patient_id       INT NOT NULL REFERENCES patients(patient_id) ON DELETE CASCADE,
    therapist_id     INT NOT NULL REFERENCES therapists(therapist_id) ON DELETE RESTRICT,
    session_date     TIMESTAMPTZ NOT NULL,
    session_status   session_status_enum NOT NULL DEFAULT 'Scheduled',
    duration_minutes SMALLINT NOT NULL DEFAULT 0 CHECK (duration_minutes >= 0),
    therapist_notes  TEXT,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE session_exercises (
    session_exercise_id SERIAL PRIMARY KEY,
    session_id          INT NOT NULL REFERENCES rehabilitation_sessions(session_id) ON DELETE CASCADE,
    exercise_id         INT NOT NULL REFERENCES exercises(exercise_id) ON DELETE RESTRICT,
    sets_completed      SMALLINT NOT NULL DEFAULT 0 CHECK (sets_completed >= 0),
    reps_completed      SMALLINT NOT NULL DEFAULT 0 CHECK (reps_completed >= 0),
    duration_minutes    SMALLINT NOT NULL DEFAULT 0 CHECK (duration_minutes >= 0),
    performance_rating  SMALLINT CHECK (performance_rating BETWEEN 1 AND 5),
    pain_reported       BOOLEAN NOT NULL DEFAULT FALSE,
    notes               TEXT
);

CREATE TABLE progress_records (
    progress_id     SERIAL PRIMARY KEY,
    patient_id      INT NOT NULL REFERENCES patients(patient_id) ON DELETE CASCADE,
    session_id      INT REFERENCES rehabilitation_sessions(session_id) ON DELETE SET NULL,
    therapist_id    INT NOT NULL REFERENCES therapists(therapist_id) ON DELETE RESTRICT,
    record_date     DATE NOT NULL DEFAULT CURRENT_DATE,
    progress_score  SMALLINT NOT NULL CHECK (progress_score BETWEEN 1 AND 10),
    mobility_change VARCHAR(120),
    milestone_notes TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
