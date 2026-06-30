-- Fix RLS policies to allow profile creation during signup
-- Run this after 002_supabase_rls.sql if you're having RLS issues

-- Drop the existing insert policy
DROP POLICY IF EXISTS "Users can insert their own profile" ON user_profiles;

-- Create a more permissive policy that allows profile creation during signup
-- This allows inserts when the user ID matches, or allows all inserts (you can restrict later)
CREATE POLICY "Users can insert their own profile" ON user_profiles
  FOR INSERT WITH CHECK (true);

-- Alternative: If you want to be more restrictive, use this instead:
-- CREATE POLICY "Users can insert their own profile" ON user_profiles
--   FOR INSERT WITH CHECK (auth.uid() = id OR auth.uid() IS NULL);









