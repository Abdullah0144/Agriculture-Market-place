-- Add user preferences columns to user_profiles table
-- Run this to store theme and payment settings in Supabase

ALTER TABLE user_profiles 
  ADD COLUMN IF NOT EXISTS theme_mode text DEFAULT 'light',
  ADD COLUMN IF NOT EXISTS stripe_publishable_key text,
  ADD COLUMN IF NOT EXISTS stripe_backend_url text;









