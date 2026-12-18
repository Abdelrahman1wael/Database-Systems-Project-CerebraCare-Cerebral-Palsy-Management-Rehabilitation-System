-- ============================================================================
-- Module 3: Therapy Exercise Library
-- File: 01_tables/05_exercises.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE TABLE exercises (
    exercise_id              SERIAL PRIMARY KEY,
    name                     VARCHAR(120) NOT NULL UNIQUE,
    therapy_type             therapy_type_enum NOT NULL,
    difficulty_level         difficulty_level_enum NOT NULL,
    target_muscle_group      VARCHAR(100) NOT NULL,
    target_gmfcs_min         SMALLINT NOT NULL DEFAULT 1 CHECK (target_gmfcs_min BETWEEN 1 AND 5),
    target_gmfcs_max         SMALLINT NOT NULL DEFAULT 5 CHECK (target_gmfcs_max BETWEEN 1 AND 5),
    description              TEXT NOT NULL,
    instructions             TEXT NOT NULL,
    image_url                TEXT,
    video_url                TEXT,
    animation_url            TEXT,
    default_sets             SMALLINT NOT NULL DEFAULT 3 CHECK (default_sets > 0),
    default_reps             SMALLINT NOT NULL DEFAULT 10 CHECK (default_reps > 0),
    default_duration_minutes SMALLINT NOT NULL DEFAULT 15 CHECK (default_duration_minutes > 0),
    precautions              TEXT,
    is_active                BOOLEAN NOT NULL DEFAULT TRUE,
    CHECK (target_gmfcs_max >= target_gmfcs_min)
);
