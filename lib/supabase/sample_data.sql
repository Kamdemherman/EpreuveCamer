-- Helper function to insert users into auth.users
CREATE OR REPLACE FUNCTION insert_user_to_auth(
    email text,
    password text
) RETURNS UUID AS $$
DECLARE
  user_id uuid;
  encrypted_pw text;
BEGIN
  user_id := gen_random_uuid();
  encrypted_pw := crypt(password, gen_salt('bf'));
  
  INSERT INTO auth.users
    (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at, recovery_sent_at, last_sign_in_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, confirmation_token, email_change, email_change_token_new, recovery_token)
  VALUES
    (gen_random_uuid(), user_id, 'authenticated', 'authenticated', email, encrypted_pw, '2023-05-03 19:41:43.585805+00', '2023-04-22 13:10:03.275387+00', '2023-04-22 13:10:31.458239+00', '{"provider":"email","providers":["email"]}', '{}', '2023-05-03 19:41:43.580424+00', '2023-05-03 19:41:43.585948+00', '', '', '', '');
  
  INSERT INTO auth.identities (provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
  VALUES
    (gen_random_uuid(), user_id, format('{"sub":"%s","email":"%s"}', user_id::text, email)::jsonb, 'email', '2023-05-03 19:41:43.582456+00', '2023-05-03 19:41:43.582497+00', '2023-05-03 19:41:43.582497+00');
  
  RETURN user_id;
END;
$$ LANGUAGE plpgsql;

-- Insert sample users
INSERT INTO public.users (id, email, full_name, education_level, specialty, system_preference, subscription_type, credits)
SELECT user_id, email, full_name, education_level, specialty, system_preference, subscription_type, credits
FROM (
  SELECT 
    insert_user_to_auth('jean.dupont@email.com', 'password123') as user_id,
    'jean.dupont@email.com' as email,
    'Jean Dupont' as full_name,
    'bac' as education_level,
    'scientifique' as specialty,
    'francophone' as system_preference,
    'premium' as subscription_type,
    10 as credits

  UNION ALL

  SELECT 
    insert_user_to_auth('mary.johnson@email.com', 'password123') as user_id,
    'mary.johnson@email.com' as email,
    'Mary Johnson' as full_name,
    'gce_a_level' as education_level,
    'science' as specialty,
    'anglophone' as system_preference,
    'free' as subscription_type,
    0 as credits

  UNION ALL

  SELECT 
    insert_user_to_auth('pierre.martin@email.com', 'password123') as user_id,
    'pierre.martin@email.com' as email,
    'Pierre Martin' as full_name,
    'probatoire' as education_level,
    'litteraire' as specialty,
    'francophone' as system_preference,
    'free' as subscription_type,
    5 as credits
) sample_users;

-- Insert subjects for francophone system
INSERT INTO public.subjects (name, code, system, education_levels) VALUES
('Mathématiques', 'MATH_FR', 'francophone', ARRAY['bepc', 'probatoire', 'bac']),
('Physique', 'PHYS_FR', 'francophone', ARRAY['probatoire', 'bac']),
('Chimie', 'CHIM_FR', 'francophone', ARRAY['probatoire', 'bac']),
('Français', 'FRAN_FR', 'francophone', ARRAY['bepc', 'probatoire', 'bac']),
('Philosophie', 'PHIL_FR', 'francophone', ARRAY['bac']),
('Histoire-Géographie', 'HIST_GEO_FR', 'francophone', ARRAY['bepc', 'probatoire', 'bac']),
('Anglais', 'ANG_FR', 'francophone', ARRAY['bepc', 'probatoire', 'bac']),
('Sciences de la Vie et de la Terre', 'SVT_FR', 'francophone', ARRAY['bepc', 'probatoire', 'bac']),
('Économie', 'ECO_FR', 'francophone', ARRAY['probatoire', 'bac']),
('Comptabilité', 'COMPT_FR', 'francophone', ARRAY['probatoire', 'bac']);

-- Insert subjects for anglophone system
INSERT INTO public.subjects (name, code, system, education_levels) VALUES
('Mathematics', 'MATH_EN', 'anglophone', ARRAY['gce_o_level', 'gce_a_level']),
('Physics', 'PHYS_EN', 'anglophone', ARRAY['gce_o_level', 'gce_a_level']),
('Chemistry', 'CHEM_EN', 'anglophone', ARRAY['gce_o_level', 'gce_a_level']),
('English Language', 'ENG_EN', 'anglophone', ARRAY['gce_o_level', 'gce_a_level']),
('Literature in English', 'LIT_EN', 'anglophone', ARRAY['gce_o_level', 'gce_a_level']),
('Geography', 'GEO_EN', 'anglophone', ARRAY['gce_o_level', 'gce_a_level']),
('History', 'HIST_EN', 'anglophone', ARRAY['gce_o_level', 'gce_a_level']),
('Biology', 'BIO_EN', 'anglophone', ARRAY['gce_o_level', 'gce_a_level']),
('Economics', 'ECO_EN', 'anglophone', ARRAY['gce_o_level', 'gce_a_level']),
('Accounting', 'ACC_EN', 'anglophone', ARRAY['gce_o_level', 'gce_a_level']);

-- Insert sample exam papers for francophone system
INSERT INTO public.exam_papers (title, subject_id, education_level, specialty, year, system, exam_type, session, is_premium)
SELECT title, subject_id, education_level, specialty, year, system, exam_type, session, is_premium
FROM (
  SELECT 
    'Épreuve de Mathématiques BAC Série C 2023' as title,
    (SELECT id FROM subjects WHERE code = 'MATH_FR') as subject_id,
    'bac' as education_level,
    'scientifique' as specialty,
    2023 as year,
    'francophone' as system,
    'bac' as exam_type,
    'normale' as session,
    true as is_premium

  UNION ALL

  SELECT 
    'Épreuve de Physique Probatoire Série C 2023' as title,
    (SELECT id FROM subjects WHERE code = 'PHYS_FR') as subject_id,
    'probatoire' as education_level,
    'scientifique' as specialty,
    2023 as year,
    'francophone' as system,
    'probatoire' as exam_type,
    'normale' as session,
    false as is_premium

  UNION ALL

  SELECT 
    'Épreuve de Français BEPC 2022' as title,
    (SELECT id FROM subjects WHERE code = 'FRAN_FR') as subject_id,
    'bepc' as education_level,
    null as specialty,
    2022 as year,
    'francophone' as system,
    'bepc' as exam_type,
    'normale' as session,
    false as is_premium

  UNION ALL

  SELECT 
    'Épreuve de Philosophie BAC Série A 2023' as title,
    (SELECT id FROM subjects WHERE code = 'PHIL_FR') as subject_id,
    'bac' as education_level,
    'litteraire' as specialty,
    2023 as year,
    'francophone' as system,
    'bac' as exam_type,
    'normale' as session,
    true as is_premium
) francophone_papers;

-- Insert sample exam papers for anglophone system
INSERT INTO public.exam_papers (title, subject_id, education_level, specialty, year, system, exam_type, session, is_premium)
SELECT title, subject_id, education_level, specialty, year, system, exam_type, session, is_premium
FROM (
  SELECT 
    'GCE A Level Mathematics 2023' as title,
    (SELECT id FROM subjects WHERE code = 'MATH_EN') as subject_id,
    'gce_a_level' as education_level,
    'science' as specialty,
    2023 as year,
    'anglophone' as system,
    'gce_a_level' as exam_type,
    'may_june' as session,
    true as is_premium

  UNION ALL

  SELECT 
    'GCE A Level Physics 2023' as title,
    (SELECT id FROM subjects WHERE code = 'PHYS_EN') as subject_id,
    'gce_a_level' as education_level,
    'science' as specialty,
    2023 as year,
    'anglophone' as system,
    'gce_a_level' as exam_type,
    'may_june' as session,
    true as is_premium

  UNION ALL

  SELECT 
    'GCE O Level English Language 2022' as title,
    (SELECT id FROM subjects WHERE code = 'ENG_EN') as subject_id,
    'gce_o_level' as education_level,
    null as specialty,
    2022 as year,
    'anglophone' as system,
    'gce_o_level' as exam_type,
    'may_june' as session,
    false as is_premium

  UNION ALL

  SELECT 
    'GCE O Level Biology 2023' as title,
    (SELECT id FROM subjects WHERE code = 'BIO_EN') as subject_id,
    'gce_o_level' as education_level,
    null as specialty,
    2023 as year,
    'anglophone' as system,
    'gce_o_level' as exam_type,
    'may_june' as session,
    false as is_premium
) anglophone_papers;

-- Add some sample favorites and history
INSERT INTO public.user_favorites (user_id, exam_paper_id)
SELECT u.id, ep.id
FROM users u, exam_papers ep
WHERE u.email = 'jean.dupont@email.com' 
  AND ep.title LIKE '%Mathématiques%'
LIMIT 2;

INSERT INTO public.user_history (user_id, exam_paper_id)
SELECT u.id, ep.id
FROM users u, exam_papers ep
WHERE u.email = 'jean.dupont@email.com'
LIMIT 3;