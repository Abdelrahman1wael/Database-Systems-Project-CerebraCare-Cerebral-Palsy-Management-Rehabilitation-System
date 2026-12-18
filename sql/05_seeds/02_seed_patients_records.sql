-- ============================================================================
-- Seed 02: Patients, Guardians & Medical Records
-- File: 05_seeds/02_seed_patients_records.sql
-- ============================================================================

SET search_path TO cerebracare, public;

INSERT INTO guardians (user_id, full_name, relationship_to_patient, phone, email, address, emergency_contact_phone) VALUES
(7,    'Amina Zahra',  'Mother', '+1-555-0201', 'amina.zahra@example.com',  '42 Oakridge Ave, Springfield', '+1-555-0901'),
(8,    'David Miller', 'Father', '+1-555-0202', 'david.miller@example.com', '118 Maple St, Springfield',    '+1-555-0902'),
(9,    'Fatima Noor',  'Mother', '+1-555-0203', 'fatima.noor@example.com',  '77 Cedar Blvd, Springfield',   '+1-555-0903'),
(NULL, 'Tariq Zahra',  'Father', '+1-555-0204', 'tariq.zahra@example.com',  '42 Oakridge Ave, Springfield', '+1-555-0901');

INSERT INTO patients (mrn, full_name, date_of_birth, gender, cp_type, topographical_distribution, current_gmfcs_level, mobility_level, qr_code_token) VALUES
('MRN-2026-001', 'Yusuf Zahra',  '2019-05-14', 'Male',   'Spastic',    'Diplegia',     2, 'Walker/Crutches', 'QR-MRN-2026-001'),
('MRN-2026-002', 'Mia Miller',   '2020-08-22', 'Female', 'Spastic',    'Hemiplegia',   1, 'Independent',     'QR-MRN-2026-002'),
('MRN-2026-003', 'Zayd Noor',    '2017-11-03', 'Male',   'Dyskinetic', 'Quadriplegia', 4, 'Wheelchair',      'QR-MRN-2026-003'),
('MRN-2026-004', 'Layla Zahra',  '2022-02-19', 'Female', 'Ataxic',     'Diplegia',     3, 'Walker/Crutches', 'QR-MRN-2026-004'),
('MRN-2026-005', 'Noah Bennett', '2018-09-10', 'Male',   'Mixed',      'Quadriplegia', 5, 'Dependent',       'QR-MRN-2026-005');

INSERT INTO patient_guardians (patient_id, guardian_id, is_primary_contact, legal_custody) VALUES
(1, 1, TRUE, TRUE), (1, 4, FALSE, TRUE), (2, 2, TRUE, TRUE),
(3, 3, TRUE, TRUE), (4, 1, TRUE, TRUE),  (5, 2, TRUE, TRUE);

INSERT INTO medical_histories (patient_id, recorded_by, birth_history, surgical_history, allergies, medications) VALUES
(1, 1, 'Preterm birth at 32 weeks; NICU stay 18 days', 'None', 'Penicillin', 'Baclofen 5mg BID'),
(2, 1, 'Full term; perinatal mild hypoxic event', 'None', 'None known', 'None'),
(3, 2, 'Full term; neonatal hyperbilirubinemia', 'Gastrostomy tube placement 2021', 'Latex', 'Trihexyphenidyl 2mg'),
(4, 2, 'Preterm birth at 34 weeks', 'None', 'None known', 'None'),
(5, 1, 'Preterm birth at 29 weeks; IVH Grade III', 'Tendon lengthening 2024', 'Sulfa drugs', 'Baclofen 10mg TID');

INSERT INTO diagnoses (patient_id, doctor_id, icd10_code, diagnosis_name, severity, diagnosis_date, is_primary) VALUES
(1, 1, 'G80.1', 'Spastic Diplegic Cerebral Palsy',   'Moderate', '2021-06-10', TRUE),
(2, 1, 'G80.2', 'Spastic Hemiplegic Cerebral Palsy', 'Mild',     '2022-03-15', TRUE),
(3, 2, 'G80.3', 'Dyskinetic Cerebral Palsy',         'Severe',   '2019-09-20', TRUE),
(4, 2, 'G80.4', 'Ataxic Cerebral Palsy',             'Moderate', '2024-01-12', TRUE),
(5, 1, 'G80.8', 'Mixed Quadriplegic Cerebral Palsy', 'Severe',   '2020-04-05', TRUE);

INSERT INTO gmfcs_assessments (patient_id, assessed_by_doc, gmfcs_level, assessment_date, mobility_notes) VALUES
(1, 1, 3, '2025-06-01', 'Required posterior walker for all indoor/outdoor distances'),
(1, 1, 2, '2026-06-01', 'Improved to walking without assistive device indoors; uses AFOs'),
(2, 1, 1, '2026-05-15', 'Walks independently; mild asymmetry on stairs'),
(3, 2, 4, '2026-04-10', 'Uses powered wheelchair for community mobility'),
(4, 2, 3, '2026-07-01', 'Uses Kaye posture walker for classroom and home'),
(5, 1, 5, '2026-03-20', 'Full manual wheelchair support with head/trunk lateral pads');

INSERT INTO assessments (patient_id, doctor_id, therapist_id, assessment_date, assessment_type, numeric_score, max_possible_score, clinical_findings, recommendations) VALUES
(1, NULL, 1, '2026-06-15', 'GMFM-88', 74.50, 100.00, 'Strong standing balance; mild ankle plantarflexor tightness', 'Continue gait training and calf stretching'),
(2, NULL, 2, '2026-06-20', 'MACS',     2.00,   5.00, 'Handles most objects with slightly reduced speed on left hand', 'Bimanual occupational therapy 2x/week'),
(3, 2, NULL, '2026-05-10', 'Ashworth Spasticity', 3.00, 4.00, 'Marked increase in tone in upper and lower extremities', 'Hydrotherapy and seated trunk stabilization');

INSERT INTO medical_documents (patient_id, uploaded_by, document_title, report_type, file_url, summary_notes) VALUES
(1, 2, '2026 Annual Neuro-Rehab Evaluation', 'Initial Evaluation', '/uploads/reports/mrn001_eval_2026.pdf', 'Shows 1-level GMFCS improvement from III to II'),
(3, 3, 'Brain MRI & Swallow Study Summary',  'Imaging/Lab',        '/uploads/reports/mrn003_mri_2026.pdf',  'Basal ganglia signal changes consistent with dyskinetic CP');
