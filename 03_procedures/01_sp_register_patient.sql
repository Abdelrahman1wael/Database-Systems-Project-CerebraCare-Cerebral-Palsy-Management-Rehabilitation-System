-- ============================================================================
-- Stored Procedure: Register Patient with Guardian & Initial Medical History
-- File: 03_procedures/01_sp_register_patient.sql
-- ============================================================================

SET search_path TO cerebracare, public;

CREATE OR REPLACE PROCEDURE sp_register_patient_with_guardian(
    IN p_mrn VARCHAR(30),
    IN p_patient_name VARCHAR(120),
    IN p_dob DATE,
    IN p_gender VARCHAR(20),
    IN p_cp_type cp_type_enum,
    IN p_distribution cp_distribution_enum,
    IN p_gmfcs_level SMALLINT,
    IN p_mobility mobility_level_enum,
    IN p_guardian_name VARCHAR(120),
    IN p_relationship VARCHAR(40),
    IN p_guardian_phone VARCHAR(30),
    IN p_guardian_email VARCHAR(150),
    IN p_guardian_address TEXT,
    IN p_birth_history TEXT,
    OUT out_patient_id INT,
    OUT out_guardian_id INT
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO patients (
        mrn, full_name, date_of_birth, gender,
        cp_type, topographical_distribution, current_gmfcs_level, mobility_level,
        qr_code_token
    ) VALUES (
        p_mrn, p_patient_name, p_dob, p_gender,
        p_cp_type, p_distribution, p_gmfcs_level, p_mobility,
        'QR-' || p_mrn
    )
    RETURNING patient_id INTO out_patient_id;

    INSERT INTO guardians (
        full_name, relationship_to_patient, phone, email, address
    ) VALUES (
        p_guardian_name, p_relationship, p_guardian_phone, p_guardian_email, p_guardian_address
    )
    RETURNING guardian_id INTO out_guardian_id;

    INSERT INTO patient_guardians (patient_id, guardian_id, is_primary_contact, legal_custody)
    VALUES (out_patient_id, out_guardian_id, TRUE, TRUE);

    INSERT INTO medical_histories (patient_id, birth_history)
    VALUES (out_patient_id, p_birth_history);
END;
$$;
