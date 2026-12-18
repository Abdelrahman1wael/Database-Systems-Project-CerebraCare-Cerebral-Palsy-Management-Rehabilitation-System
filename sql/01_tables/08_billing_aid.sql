-- ============================================================================
-- Module 7: Financial Assistance & Billing
-- File: 01_tables/08_billing_aid.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE TABLE donations (
    donation_id     SERIAL PRIMARY KEY,
    donor_name      VARCHAR(150) NOT NULL,
    donor_type      donor_type_enum NOT NULL,
    amount          NUMERIC(12,2) NOT NULL CHECK (amount > 0),
    remaining_funds NUMERIC(12,2) NOT NULL CHECK (remaining_funds >= 0),
    donation_date   DATE NOT NULL DEFAULT CURRENT_DATE,
    purpose         TEXT NOT NULL,
    is_restricted   BOOLEAN NOT NULL DEFAULT FALSE,
    CHECK (remaining_funds <= amount)
);

CREATE TABLE invoices (
    invoice_id         SERIAL PRIMARY KEY,
    invoice_number     VARCHAR(40) NOT NULL UNIQUE,
    patient_id         INT NOT NULL REFERENCES patients(patient_id) ON DELETE CASCADE,
    appointment_id     INT REFERENCES appointments(appointment_id) ON DELETE SET NULL,
    assignment_id      INT REFERENCES equipment_assignments(assignment_id) ON DELETE SET NULL,
    issue_date         DATE NOT NULL DEFAULT CURRENT_DATE,
    due_date           DATE NOT NULL,
    total_amount       NUMERIC(10,2) NOT NULL CHECK (total_amount >= 0),
    aid_covered_amount NUMERIC(10,2) NOT NULL DEFAULT 0.00 CHECK (aid_covered_amount >= 0),
    paid_amount        NUMERIC(10,2) NOT NULL DEFAULT 0.00 CHECK (paid_amount >= 0),
    balance_due        NUMERIC(10,2) GENERATED ALWAYS AS (GREATEST(total_amount - aid_covered_amount - paid_amount, 0)) STORED,
    status             invoice_status_enum NOT NULL DEFAULT 'Pending',
    description        TEXT NOT NULL,
    CHECK (due_date >= issue_date)
);

CREATE TABLE payments (
    payment_id       SERIAL PRIMARY KEY,
    invoice_id       INT NOT NULL REFERENCES invoices(invoice_id) ON DELETE CASCADE,
    payment_date     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    amount           NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    payment_method   payment_method_enum NOT NULL,
    reference_number VARCHAR(80),
    recorded_by      INT REFERENCES users(user_id) ON DELETE SET NULL
);

CREATE TABLE financial_assistance (
    assistance_id    SERIAL PRIMARY KEY,
    patient_id       INT NOT NULL REFERENCES patients(patient_id) ON DELETE CASCADE,
    guardian_id      INT NOT NULL REFERENCES guardians(guardian_id) ON DELETE RESTRICT,
    donation_id      INT REFERENCES donations(donation_id) ON DELETE SET NULL,
    invoice_id       INT REFERENCES invoices(invoice_id) ON DELETE SET NULL,
    requested_amount NUMERIC(10,2) NOT NULL CHECK (requested_amount > 0),
    approved_amount  NUMERIC(10,2) NOT NULL DEFAULT 0.00 CHECK (approved_amount >= 0),
    application_date DATE NOT NULL DEFAULT CURRENT_DATE,
    status           aid_status_enum NOT NULL DEFAULT 'Submitted',
    reviewed_by      INT REFERENCES users(user_id) ON DELETE SET NULL,
    justification    TEXT NOT NULL,
    decision_date    DATE
);
