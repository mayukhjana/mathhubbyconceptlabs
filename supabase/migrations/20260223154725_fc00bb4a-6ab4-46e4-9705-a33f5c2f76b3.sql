
-- Fix 1: Teachers table - remove overly broad public SELECT, keep scoped access
DROP POLICY IF EXISTS "Anyone can view teachers" ON public.teachers;

-- Fix 2: Profiles table - remove policy that leaks student data
DROP POLICY IF EXISTS "Anyone can view teacher profiles" ON public.profiles;

-- Add a PERMISSIVE SELECT policy for profiles: users see own profile, admins see all
CREATE POLICY "Users can view own profile permissive"
ON public.profiles
FOR SELECT
USING (auth.uid() = id);

CREATE POLICY "Admins can view all profiles"
ON public.profiles
FOR SELECT
USING (has_role(auth.uid(), 'admin'::app_role));

-- For leaderboard/mentorship: allow viewing just the display name of any user (via a function)
CREATE OR REPLACE FUNCTION public.get_profile_display_name(_user_id uuid)
RETURNS text
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT COALESCE(full_name, username, 'Anonymous')
  FROM public.profiles
  WHERE id = _user_id;
$$;

-- Teachers: create a secure view excluding sensitive columns for public access
CREATE OR REPLACE VIEW public.public_teachers AS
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

-- Keep the existing scoped SELECT policy for teachers (own + approved)
-- "Users can view their own teacher application" already handles this
