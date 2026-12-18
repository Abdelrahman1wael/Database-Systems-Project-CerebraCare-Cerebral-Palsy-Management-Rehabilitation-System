-- ============================================================================
-- CerebraCare (CP-RMS)
-- File: 00_init/02_enums.sql
-- Description: Domain ENUM types for strict data validation across all modules.
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE TYPE cp_type_enum AS ENUM ('Spastic', 'Dyskinetic', 'Ataxic', 'Mixed');
CREATE TYPE cp_distribution_enum AS ENUM ('Hemiplegia', 'Diplegia', 'Quadriplegia', 'Monoplegia', 'Triplegia');
CREATE TYPE mobility_level_enum AS ENUM ('Independent', 'Walker/Crutches', 'Wheelchair', 'Dependent');

CREATE TYPE appointment_type_enum AS ENUM ('Consultation', 'Physiotherapy', 'Occupational Therapy', 'Assessment', 'Follow-up');
CREATE TYPE appointment_status_enum AS ENUM ('Scheduled', 'Confirmed', 'Completed', 'Cancelled', 'No-Show');

CREATE TYPE therapy_type_enum AS ENUM ('Physical', 'Occupational', 'Speech', 'Hydrotherapy');
CREATE TYPE difficulty_level_enum AS ENUM ('Beginner', 'Intermediate', 'Advanced');
CREATE TYPE plan_status_enum AS ENUM ('Active', 'Completed', 'On-Hold', 'Discontinued');
CREATE TYPE session_status_enum AS ENUM ('Scheduled', 'Present', 'Absent', 'Excused', 'Late', 'Completed');

CREATE TYPE report_type_enum AS ENUM ('Initial Evaluation', 'Progress Report', 'Discharge Summary', 'Specialist Referral', 'Imaging/Lab');

CREATE TYPE equipment_category_enum AS ENUM ('Wheelchair', 'Walker', 'Ankle-Foot Orthosis (AFO)', 'Standing Frame', 'Gait Trainer', 'Communication Aid');
CREATE TYPE equipment_status_enum AS ENUM ('Available', 'Assigned', 'Under Maintenance', 'Retired');
CREATE TYPE maintenance_type_enum AS ENUM ('Routine Inspection', 'Repair', 'Part Replacement', 'Sanitization');

CREATE TYPE invoice_status_enum AS ENUM ('Pending', 'Partially Paid', 'Paid', 'Overdue', 'Waived');
CREATE TYPE payment_method_enum AS ENUM ('Cash', 'Card', 'Bank Transfer', 'Insurance', 'Mobile Money');
CREATE TYPE donor_type_enum AS ENUM ('Individual', 'Corporate', 'NGO', 'Government Grant');
CREATE TYPE aid_status_enum AS ENUM ('Submitted', 'Under Review', 'Approved', 'Rejected', 'Disbursed');

CREATE TYPE notification_type_enum AS ENUM ('Appointment Reminder', 'Progress Update', 'Billing Alert', 'Equipment Due', 'System');
CREATE TYPE audit_action_enum AS ENUM ('INSERT', 'UPDATE', 'DELETE', 'LOGIN', 'ACCESS');
