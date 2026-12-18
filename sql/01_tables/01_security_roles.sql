-- ============================================================================
-- Module 10: User Roles & Security
-- File: 01_tables/01_security_roles.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE TABLE users (
    user_id       SERIAL PRIMARY KEY,
    username      VARCHAR(60) NOT NULL UNIQUE,
    email         VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name     VARCHAR(120) NOT NULL,
    phone         VARCHAR(30),
    is_active     BOOLEAN NOT NULL DEFAULT TRUE,
    last_login_at TIMESTAMPTZ,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE roles (
    role_id     SERIAL PRIMARY KEY,
    role_name   VARCHAR(30) NOT NULL UNIQUE CHECK (role_name IN ('admin', 'doctor', 'therapist', 'parent')),
    description TEXT NOT NULL
);

CREATE TABLE user_roles (
    user_id     INT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    role_id     INT NOT NULL REFERENCES roles(role_id) ON DELETE CASCADE,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, role_id)
);

CREATE TABLE permissions (
    permission_id   SERIAL PRIMARY KEY,
    permission_code VARCHAR(80) NOT NULL UNIQUE,
    module_name     VARCHAR(60) NOT NULL,
    description     TEXT NOT NULL
);

CREATE TABLE role_permissions (
    role_id       INT NOT NULL REFERENCES roles(role_id) ON DELETE CASCADE,
    permission_id INT NOT NULL REFERENCES permissions(permission_id) ON DELETE CASCADE,
    PRIMARY KEY (role_id, permission_id)
);

CREATE TABLE audit_logs (
    log_id      BIGSERIAL PRIMARY KEY,
    user_id     INT REFERENCES users(user_id) ON DELETE SET NULL,
    action_type audit_action_enum NOT NULL,
    table_name  VARCHAR(80) NOT NULL,
    record_id   VARCHAR(80),
    old_values  JSONB,
    new_values  JSONB,
    ip_address  INET,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
