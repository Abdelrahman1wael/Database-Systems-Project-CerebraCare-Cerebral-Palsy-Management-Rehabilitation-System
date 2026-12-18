-- ============================================================================
-- Seed 03: Exercises, Treatment Plans, Appointments, Sessions & Progress
-- File: 05_seeds/03_seed_rehab_exercises.sql
-- ============================================================================

SET search_path TO cerebracare, public;

INSERT INTO exercises (name, therapy_type, difficulty_level, target_muscle_group, target_gmfcs_min, target_gmfcs_max, description, instructions, image_url, video_url, animation_url, default_sets, default_reps, default_duration_minutes, precautions) VALUES
('Seated Trunk Rotation',         'Physical',     'Beginner',     'Core & Obliques',      1, 5, 'Improves sitting balance and trunk dissociation.', 'Sit upright on therapy bench, reach across midline to tap target.', '/media/ex/trunk_rot.png', '/media/ex/trunk_rot.mp4', '/media/ex/trunk_rot.lottie', 3, 10, 10, 'Support pelvis if GMFCS IV-V'),
('Heel-Cord Wall Stretch',        'Physical',     'Beginner',     'Gastrocnemius/Soleus', 1, 3, 'Reduces equinus tightness in spastic diplegia.', 'Stand facing wall with affected foot back, heel flat, lean gently.', '/media/ex/heel_stretch.png', '/media/ex/heel_stretch.mp4', NULL, 3, 8, 10, 'Avoid bouncing; hold 20 seconds'),
('Sit-to-Stand Transitions',      'Physical',     'Intermediate', 'Quadriceps & Gluteals',1, 3, 'Builds lower-limb strength for functional transfers.', 'From 90-degree bench, lean nose-over-toes and stand smoothly.', '/media/ex/sit_stand.png', '/media/ex/sit_stand.mp4', '/media/ex/sit_stand.lottie', 3, 12, 15, 'Monitor knee alignment'),
('Bimanual Pegboard Transfer',    'Occupational', 'Beginner',     'Fine Motor & Grip',    1, 4, 'Encourages bilateral hand coordination.', 'Grasp large pegs with affected hand, stabilize board with other.', '/media/ex/pegboard.png', '/media/ex/pegboard.mp4', NULL, 4, 15, 15, 'Use larger pegs for MACS III+'),
('Supported Treadmill Gait',      'Physical',     'Advanced',     'Full Lower Extremity', 1, 3, 'Promotes symmetrical stride length and cadence.', 'Walk at 1.2 km/h with harness or handrail support.', '/media/ex/treadmill.png', '/media/ex/treadmill.mp4', NULL, 2, 1, 20, 'Check AFO fit before starting'),
('Warm-Pool Trunk Stabilization', 'Hydrotherapy', 'Beginner',     'Core & Postural',      2, 5, 'Uses water buoyancy to reduce spasticity and aid movement.', 'Float with therapist support, practice gentle kicking and reach.', '/media/ex/hydro.png', NULL, NULL, 3, 10, 25, 'Maintain 33C water temperature');

INSERT INTO treatment_plans (patient_id, doctor_id, therapist_id, title, goal_description, start_date, end_date, frequency_per_week, status, approved_at) VALUES
(1, 1, 1, 'Gait & Balance Independence Plan', 'Improve community ambulation and reduce calf spasticity', '2026-06-01', '2026-12-31', 3, 'Active', '2026-06-01 10:00:00+00'),
(2, 1, 2, 'Bimanual Fine Motor Plan',         'Increase left-hand grasp and release speed for school tasks', '2026-06-15', '2026-12-15', 2, 'Active', '2026-06-15 11:30:00+00'),
(3, 2, 3, 'Hydrotherapy & Tone Management',   'Reduce involuntary movements and improve seated posture', '2026-05-01', '2026-11-30', 2, 'Active', '2026-05-01 09:00:00+00'),
(4, 2, 1, 'Walker Endurance & Core Plan',     'Increase walker distance to 100m without fatigue', '2026-07-01', '2026-12-31', 2, 'Active', '2026-07-01 14:00:00+00');

INSERT INTO treatment_exercises (plan_id, exercise_id, target_sets, target_reps, target_duration_minutes, therapist_notes) VALUES
(1, 2, 3, 8,  10, 'Perform prior to gait training'),
(1, 3, 3, 12, 15, 'Focus on symmetrical push-off'),
(1, 5, 2, 1,  20, 'With bilateral AFOs'),
(2, 4, 4, 15, 15, 'Encourage supination during placement'),
(3, 1, 3, 10, 10, 'Use pelvic strap for stability'),
(3, 6, 3, 10, 25, 'Warm pool session'),
(4, 1, 3, 10, 10, 'Core warm-up'),
(4, 3, 2, 10, 15, 'With therapist standby assist');

INSERT INTO appointments (patient_id, doctor_id, therapist_id, scheduled_start, scheduled_end, appointment_type, status, room_number) VALUES
(1, NULL, 1, '2026-11-02 09:00:00+02', '2026-11-02 09:45:00+02', 'Physiotherapy',        'Completed', 'PT-101'),
(1, NULL, 1, '2026-11-04 09:00:00+02', '2026-11-04 09:45:00+02', 'Physiotherapy',        'Completed', 'PT-101'),
(1, NULL, 1, '2026-11-09 09:00:00+02', '2026-11-09 09:45:00+02', 'Physiotherapy',        'Completed', 'PT-101'),
(1, NULL, 1, '2026-11-11 09:00:00+02', '2026-11-11 09:45:00+02', 'Physiotherapy',        'Completed', 'PT-101'),
(1, NULL, 1, '2026-11-16 09:00:00+02', '2026-11-16 09:45:00+02', 'Physiotherapy',        'Completed', 'PT-101'),
(2, NULL, 2, '2026-11-05 10:00:00+02', '2026-11-05 10:45:00+02', 'Occupational Therapy', 'Completed', 'OT-202'),
(3, NULL, 3, '2026-11-07 11:00:00+02', '2026-11-07 11:45:00+02', 'Physiotherapy',        'Completed', 'POOL-1'),
(1, 1, NULL, CURRENT_TIMESTAMP + INTERVAL '2 days', CURRENT_TIMESTAMP + INTERVAL '2 days 45 minutes', 'Follow-up', 'Confirmed', 'DOC-01'),
(2, NULL, 2, CURRENT_TIMESTAMP + INTERVAL '3 days', CURRENT_TIMESTAMP + INTERVAL '3 days 45 minutes', 'Occupational Therapy', 'Scheduled', 'OT-202'),
(4, NULL, 1, CURRENT_TIMESTAMP + INTERVAL '4 days', CURRENT_TIMESTAMP + INTERVAL '4 days 45 minutes', 'Physiotherapy', 'Scheduled', 'PT-101');

INSERT INTO rehabilitation_sessions (appointment_id, plan_id, patient_id, therapist_id, session_date, session_status, duration_minutes, therapist_notes) VALUES
(1, 1, 1, 1, '2026-11-02 09:00:00+02', 'Completed', 45, 'Good energy; completed all sets'),
(2, 1, 1, 1, '2026-11-04 09:00:00+02', 'Completed', 45, 'Improved heel strike on left side'),
(3, 1, 1, 1, '2026-11-09 09:00:00+02', 'Completed', 45, 'Increased treadmill duration to 20 min'),
(4, 1, 1, 1, '2026-11-11 09:00:00+02', 'Late',      35, 'Arrived 10 min late; focused on sit-to-stand'),
(5, 1, 1, 1, '2026-11-16 09:00:00+02', 'Completed', 45, 'Milestone: 12 unassisted sit-to-stands'),
(6, 2, 2, 2, '2026-11-05 10:00:00+02', 'Completed', 45, 'Faster pegboard transfer time'),
(7, 3, 3, 3, '2026-11-07 11:00:00+02', 'Absent',     0, 'Guardian called: mild fever');

INSERT INTO session_exercises (session_id, exercise_id, sets_completed, reps_completed, duration_minutes, performance_rating, pain_reported) VALUES
(1, 2, 3, 8,  10, 4, FALSE), (1, 3, 3, 10, 15, 4, FALSE),
(2, 3, 3, 12, 15, 5, FALSE), (2, 5, 2, 1,  18, 4, FALSE),
(5, 3, 3, 12, 15, 5, FALSE), (5, 5, 2, 1,  20, 5, FALSE),
(6, 4, 4, 15, 15, 4, FALSE);

INSERT INTO progress_records (patient_id, session_id, therapist_id, record_date, progress_score, mobility_change, milestone_notes) VALUES
(1, 1, 1, '2026-11-02', 6, 'Stable indoor gait',             'Baseline November score'),
(1, 2, 1, '2026-11-04', 7, 'Better left heel strike',        'Reduced toe-walking'),
(1, 3, 1, '2026-11-09', 7, 'Longer treadmill endurance',     '20 min continuous'),
(1, 4, 1, '2026-11-11', 8, 'Stronger eccentric control',     'Controlled descent'),
(1, 5, 1, '2026-11-16', 9, 'Unassisted sit-to-stand x12',    'Ready for outdoor uneven terrain'),
(2, 6, 2, '2026-11-05', 8, 'Improved left pinch grip',       'Completed 15 pegs in 90s'),
(3, NULL, 3, '2026-10-25', 5, 'Maintained seated posture 15m', 'Good tolerance in warm pool');
