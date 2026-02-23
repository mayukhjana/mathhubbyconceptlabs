
-- Fix the SECURITY DEFINER view issue by recreating as SECURITY INVOKER
DROP VIEW IF EXISTS public.public_teachers;

CREATE VIEW public.public_teachers
WITH (security_invoker = true)
AS
SELECT 
  t.id,
  t.user_id,
  t.specialization,
  t.bio,
  t.hourly_rate,
  t.experience_years,
  t.qualification,
  t.topics,
  t.languages,
  t.about_mentor,
  t.verification_status,
  t.current_company,
  t.achievements,
  t.created_at,
  p.full_name,
  p.avatar_url
FROM public.teachers t
LEFT JOIN public.profiles p ON p.id = t.user_id
WHERE t.verification_status = 'approved';

-- We need a permissive SELECT policy on teachers for the view to work
-- Only show approved teachers or own profile
CREATE POLICY "Public can view approved teachers"
ON public.teachers
FOR SELECT
USING (verification_status = 'approved' OR auth.uid() = user_id);
