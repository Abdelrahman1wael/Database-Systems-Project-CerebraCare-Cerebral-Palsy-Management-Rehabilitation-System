-- ============================================================================
-- Module 8: Parent & Guardian Portal & Notifications
-- File: 01_tables/09_portal_notifications.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE TABLE notifications (
    notification_id   SERIAL PRIMARY KEY,
    user_id           INT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    notification_type notification_type_enum NOT NULL,
    title             VARCHAR(150) NOT NULL,
    message           TEXT NOT NULL,
    is_read           BOOLEAN NOT NULL DEFAULT FALSE,
    created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE messages (
    message_id        SERIAL PRIMARY KEY,
    sender_user_id    INT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    recipient_user_id INT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    patient_id        INT NOT NULL REFERENCES patients(patient_id) ON DELETE CASCADE,
    subject           VARCHAR(150) NOT NULL,
    body              TEXT NOT NULL,
    is_read           BOOLEAN NOT NULL DEFAULT FALSE,
    sent_at           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CHECK (sender_user_id <> recipient_user_id)
);
