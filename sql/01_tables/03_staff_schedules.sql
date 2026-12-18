-- ============================================================================
-- Module 6 (Part A): Doctors, Therapists & Weekly Schedules
-- File: 01_tables/03_staff_schedules.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE TABLE doctors (
    doctor_id        SERIAL PRIMARY KEY,
    user_id          INT NOT NULL UNIQUE REFERENCES users(user_id) ON DELETE CASCADE,
    full_name        VARCHAR(120) NOT NULL,
    specialization   VARCHAR(100) NOT NULL,
    license_number   VARCHAR(60) NOT NULL UNIQUE,
    phone            VARCHAR(30),
    consultation_fee NUMERIC(10,2) NOT NULL DEFAULT 0.00 CHECK (consultation_fee >= 0),
    is_available     BOOLEAN NOT NULL DEFAULT TRUE,
    hire_date        DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE therapists (
    therapist_id      SERIAL PRIMARY KEY,
    user_id           INT NOT NULL UNIQUE REFERENCES users(user_id) ON DELETE CASCADE,
    full_name         VARCHAR(120) NOT NULL,
    therapy_specialty therapy_type_enum NOT NULL,
    license_number    VARCHAR(60) NOT NULL UNIQUE,
    phone             VARCHAR(30),
    session_fee       NUMERIC(10,2) NOT NULL DEFAULT 0.00 CHECK (session_fee >= 0),
    is_available      BOOLEAN NOT NULL DEFAULT TRUE,
    hire_date         DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE therapist_schedules (
    schedule_id  SERIAL PRIMARY KEY,
    therapist_id INT NOT NULL REFERENCES therapists(therapist_id) ON DELETE CASCADE,
    day_of_week  SMALLINT NOT NULL CHECK (day_of_week BETWEEN 0 AND 6),
    start_time   TIME NOT NULL,
    end_time     TIME NOT NULL,
    is_active    BOOLEAN NOT NULL DEFAULT TRUE,
    CHECK (end_time > start_time)
);
