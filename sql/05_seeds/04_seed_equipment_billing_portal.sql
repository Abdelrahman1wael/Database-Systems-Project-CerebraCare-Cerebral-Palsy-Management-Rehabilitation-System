-- ============================================================================
-- Seed 04: Equipment, Billing, Donations, Financial Aid & Portal
-- File: 05_seeds/04_seed_equipment_billing_portal.sql
-- ============================================================================

SET search_path TO cerebracare, public;

INSERT INTO equipment (serial_number, name, category, size_spec, purchase_date, unit_cost, status, condition_notes) VALUES
('EQ-WC-1001', 'Pediatric Tilt-in-Space Wheelchair', 'Wheelchair',                '14-inch seat', '2024-04-10', 1850.00, 'Available', 'Good condition, padded headrest'),
('EQ-WK-2001', 'Kaye Posterior Posture Walker',      'Walker',                    'Medium',       '2025-01-15',  420.00, 'Available', 'Swivel front wheels'),
('EQ-AF-3001', 'Bilateral Hinged AFO Pair',          'Ankle-Foot Orthosis (AFO)', 'Pediatric M',  '2026-02-01',  310.00, 'Available', 'Custom straps'),
('EQ-GT-4001', 'Rifton Pacer Gait Trainer',          'Gait Trainer',              'Medium',       '2024-09-20', 2400.00, 'Under Maintenance', 'Brake cable replacement');

INSERT INTO equipment_assignments (equipment_id, patient_id, assigned_by_thp, assigned_date, expected_return_date, fitting_notes) VALUES
(1, 3, 3, '2026-05-15', '2027-05-15', 'Fitted with lateral trunk supports'),
(2, 4, 1, '2026-07-05', '2027-01-05', 'Handle height set to 58cm');

INSERT INTO equipment_maintenance (equipment_id, maintenance_date, maintenance_type, cost, performed_by, next_due_date, notes) VALUES
(4, '2026-11-10', 'Part Replacement', 145.00, 'MedTech Mobility Services', '2027-05-10', 'Replacing rear wheel brake assembly'),
(1, '2026-05-10', 'Routine Inspection', 40.00, 'Clinic Tech Team', '2026-11-10', 'Tire pressure and cushion check passed');

INSERT INTO donations (donor_name, donor_type, amount, remaining_funds, donation_date, purpose, is_restricted) VALUES
('HopeSteps Foundation',  'NGO',       15000.00, 15000.00, '2026-01-15', 'Subsidize pediatric physiotherapy and assistive devices', TRUE),
('Apex Healthcare Group', 'Corporate', 10000.00, 10000.00, '2026-04-01', 'General patient financial assistance fund', FALSE);

INSERT INTO invoices (invoice_number, patient_id, appointment_id, issue_date, due_date, total_amount, description) VALUES
('INV-2026-0001', 1, 1, '2026-11-02', '2026-12-02', 400.00, 'November Physiotherapy Package (5 Sessions)'),
('INV-2026-0002', 2, 6, '2026-11-05', '2026-12-05', 170.00, 'Occupational Therapy & MACS Evaluation'),
('INV-2026-0003', 3, 7, '2026-11-07', '2026-12-07', 650.00, 'Hydrotherapy & Wheelchair Fitting Fee');

INSERT INTO payments (invoice_id, amount, payment_method, reference_number, recorded_by) VALUES
(1, 400.00, 'Card',          'TXN-88412', 1),
(2,  85.00, 'Bank Transfer', 'TRF-33109', 1);

INSERT INTO financial_assistance (patient_id, guardian_id, donation_id, invoice_id, requested_amount, approved_amount, status, reviewed_by, justification) VALUES
(3, 3, 1, 3, 500.00, 450.00, 'Approved', 1, 'Single-income household; high ongoing assistive equipment costs');

INSERT INTO notifications (user_id, notification_type, title, message) VALUES
(7, 'Progress Update',      'Yusuf reached a new milestone!', 'Yusuf completed 12 unassisted sit-to-stands in today''s session.'),
(7, 'Appointment Reminder', 'Upcoming Follow-up',             'Reminder: Follow-up with Dr. Khaled Hassan in 2 days.'),
(9, 'Billing Alert',        'Financial Assistance Approved',  '$450.00 from HopeSteps Foundation has been applied to INV-2026-0003.');

INSERT INTO messages (sender_user_id, recipient_user_id, patient_id, subject, body) VALUES
(7, 4, 1, 'Home stretching question', 'Hi Omar, should Yusuf wear his AFOs during the evening heel-cord stretch?'),
(4, 7, 1, 'Re: Home stretching question', 'Hi Amina, please remove the AFOs for the stretch so the ankle gets full range, then put them back on for walking.');
