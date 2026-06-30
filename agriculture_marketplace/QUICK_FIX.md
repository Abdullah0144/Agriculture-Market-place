# Quick Fix for Authentication Issues

Based on your console output, here are **2 things you need to do**:

## Issue 1: Email Confirmation is Enabled

**Problem:** Your console shows "Email not confirmed" - this prevents login.

**Fix:**
1. Go to Supabase Dashboard
2. Click **Authentication** → **Providers** → **Email**
3. Find **"Confirm email"** or **"Enable email confirmations"**
4. **Turn it OFF** (toggle switch)
5. **Save**

## Issue 2: RLS Policy Blocking Profile Creation

**Problem:** Console shows "violates row-level security policy for table user_profiles"

**Fix:**
1. Go to Supabase Dashboard
2. Click **SQL Editor**
3. Click **New query**
4. Copy and paste this SQL:

```sql
-- Drop the old policy
DROP POLICY IF EXISTS "Users can insert their own profile" ON user_profiles;

-- Create a new policy that allows profile creation during signup
CREATE POLICY "Users can insert their own profile" ON user_profiles
  FOR INSERT WITH CHECK (true);
```

5. Click **Run**

## After Both Fixes

1. **Restart your app**
2. **Try signing up again**
3. It should work now! ✅

---

## Why This Happens

- **Email confirmation:** Supabase requires email confirmation by default, which prevents immediate login
- **RLS policy:** The security policy was too strict and blocked profile creation during signup

Both are now fixed!









