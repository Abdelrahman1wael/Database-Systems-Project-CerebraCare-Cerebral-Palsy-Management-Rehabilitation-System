-- ============================================================================
-- Seed 01: Security, Roles, Permissions, Users, Doctors & Therapists
-- File: 05_seeds/01_seed_security_staff.sql
-- ============================================================================

SET search_path TO cerebracare, public;

INSERT INTO roles (role_name, description) VALUES
('admin',     'System administrator with full access to configuration, billing, and audit logs'),
('doctor',    'Pediatric neurologist / rehabilitation physician who diagnoses and approves treatment plans'),
('therapist', 'Physical, occupational, or speech therapist who conducts rehab sessions and tracks progress'),
('parent',    'Parent or legal guardian with portal access to their child''s plans, progress, and billing');

INSERT INTO permissions (permission_code, module_name, description) VALUES
('patients.read',       'Patient Management',  'View patient profiles and demographics'),
('patients.write',      'Patient Management',  'Create and update patient records'),
('records.write',       'Medical Records',     'Add diagnoses, assessments, and medical documents'),
('plans.approve',       'Rehabilitation',      'Approve and prescribe treatment plans'),
('sessions.conduct',    'Rehabilitation',      'Record therapy sessions, exercises, and progress'),
('appointments.manage', 'Appointments',        'Book, reschedule, and cancel appointments'),
('equipment.manage',    'Assistive Equipment', 'Assign equipment and log maintenance'),
('billing.manage',      'Financial & Billing', 'Create invoices, record payments, review aid'),
('portal.view',         'Parent Portal',       'View child treatment plan, progress, and messages'),
('audit.read',          'Security & Audit',    'View system audit logs and user accounts');

INSERT INTO role_permissions (role_id, permission_id)
SELECT r.role_id, p.permission_id FROM roles r, permissions p WHERE r.role_name = 'admin';

INSERT INTO role_permissions (role_id, permission_id)
SELECT r.role_id, p.permission_id FROM roles r, permissions p
WHERE r.role_name = 'doctor'
  AND p.permission_code IN ('patients.read', 'patients.write', 'records.write', 'plans.approve', 'appointments.manage');

INSERT INTO role_permissions (role_id, permission_id)
SELECT r.role_id, p.permission_id FROM roles r, permissions p
WHERE r.role_name = 'therapist'
  AND p.permission_code IN ('patients.read', 'records.write', 'sessions.conduct', 'appointments.manage', 'equipment.manage');

INSERT INTO role_permissions (role_id, permission_id)
SELECT r.role_id, p.permission_id FROM roles r, permissions p
WHERE r.role_name = 'parent'
  AND p.permission_code IN ('portal.view');

INSERT INTO users (username, email, password_hash, full_name, phone) VALUES
('admin_sara',    'sara.admin@cerebracare.org',    '$2b$12$hashed_admin_pw_001',  'Sara Al-Mansoor',    '+1-555-0100'),
('dr_khaled',     'khaled.neuro@cerebracare.org',  '$2b$12$hashed_doc_pw_002',    'Dr. Khaled Hassan',  '+1-555-0101'),
('dr_elena',      'elena.rehab@cerebracare.org',   '$2b$12$hashed_doc_pw_003',    'Dr. Elena Rostova',  '+1-555-0102'),
('pt_omar',       'omar.pt@cerebracare.org',       '$2b$12$hashed_pt_pw_004',     'Omar Farooq, PT',    '+1-555-0103'),
('ot_nadia',      'nadia.ot@cerebracare.org',      '$2b$12$hashed_ot_pw_005',     'Nadia Chen, OT',     '+1-555-0104'),
('pt_liam',       'liam.pt@cerebracare.org',       '$2b$12$hashed_pt_pw_006',     'Liam O''Connor, PT', '+1-555-0105'),
('parent_amina',  'amina.zahra@example.com',       '$2b$12$hashed_parent_pw_007', 'Amina Zahra',        '+1-555-0201'),
('parent_david',  'david.miller@example.com',      '$2b$12$hashed_parent_pw_008', 'David Miller',       '+1-555-0202'),
('parent_fatima', 'fatima.noor@example.com',       '$2b$12$hashed_parent_pw_009', 'Fatima Noor',        '+1-555-0203');

INSERT INTO user_roles (user_id, role_id) VALUES
(1, 1), (2, 2), (3, 2), (4, 3), (5, 3), (6, 3), (7, 4), (8, 4), (9, 4);

INSERT INTO doctors (user_id, full_name, specialization, license_number, phone, consultation_fee, hire_date) VALUES
(2, 'Dr. Khaled Hassan', 'Pediatric Neurology',         'MD-NEURO-4410', '+1-555-0101', 150.00, '2021-03-15'),
(3, 'Dr. Elena Rostova', 'Pediatric Physical Medicine', 'MD-PMR-5521',   '+1-555-0102', 140.00, '2022-06-01');

INSERT INTO therapists (user_id, full_name, therapy_specialty, license_number, phone, session_fee, hire_date) VALUES
(4, 'Omar Farooq, PT',    'Physical',     'PT-9012', '+1-555-0103', 80.00, '2022-01-10'),
(5, 'Nadia Chen, OT',     'Occupational', 'OT-7734', '+1-555-0104', 85.00, '2023-02-20'),
(6, 'Liam O''Connor, PT', 'Hydrotherapy', 'PT-8845', '+1-555-0105', 90.00, '2023-09-01');

INSERT INTO therapist_schedules (therapist_id, day_of_week, start_time, end_time) VALUES
(1, 1, '08:00', '16:00'), (1, 3, '08:00', '16:00'), (1, 5, '08:00', '14:00'),
(2, 2, '09:00', '17:00'), (2, 4, '09:00', '17:00'),
(3, 1, '10:00', '18:00'), (3, 4, '10:00', '18:00');
