# Troubleshooting Guide

## Problem: User Created But Redirected to Role Selection

**Symptom:** After signing up, the user appears in Supabase Authentication, but the app redirects back to role selection instead of the home screen.

**Cause:** Supabase email confirmation is enabled, so users need to confirm their email before they can log in.

### Solution 1: Disable Email Confirmation (For Testing)

1. Go to your Supabase dashboard
2. Click **Authentication** → **Settings** (or **Providers**)
3. Find **"Enable email confirmations"** or **"Confirm email"**
4. **Turn it OFF** (toggle switch)
5. Save the changes
6. Try signing up again

### Solution 2: Keep Email Confirmation Enabled

If you want to keep email confirmation enabled:

1. After signup, check your email inbox
2. Click the confirmation link in the email
3. Then try logging in again

### Solution 3: Check Console Logs

1. Run your app with debugging enabled
2. Look for these messages in the console:
   - "User loaded: [email], role: [role]" - means user was found
   - "No user found in Supabase" - means user wasn't found
   - "Error loading user: [error]" - means there was an error

3. If you see "No user found", check:
   - Is Supabase initialized? (Should see "Supabase initialized successfully")
   - Is the user confirmed in Supabase dashboard?
   - Check Authentication → Users → find your user → is "Email Confirmed" checked?

## Other Common Issues

### "Supabase not initialized" error
- Check `lib/config.dart` - are the keys set correctly?
- Make sure keys have quotes around them: `'https://...'`
- Restart the app after changing config

### "Row Level Security" error
- Make sure you ran `migrations/002_supabase_rls.sql`
- Check that all tables have RLS enabled

### Can't upload images / Image Upload Issues
1. **Check if storage bucket exists:**
   - Go to Supabase Dashboard > Storage
   - Make sure bucket `crop-images` exists
   - If not, create it with "Public bucket" enabled

2. **Check storage policies:**
   - Run `migrations/005_storage_policies.sql` in Supabase SQL Editor
   - Or manually add policies in Storage > Policies tab

3. **Common error messages:**
   - "Storage bucket not found" → Create the bucket in Dashboard
   - "Permission denied" → Check/add storage policies
   - "User not authenticated" → Make sure you're logged in
   - "Image too large" → Reduce image size (max 5MB)

4. **Quick fix steps:**
   ```
   1. Go to Supabase Dashboard > Storage
   2. Verify bucket named: crop-images exists (or create it)
   3. Enable "Public bucket"
   4. Go to SQL Editor
   5. Run: migrations/005_storage_policies.sql
   ```

5. **Test image upload:**
   - Log in as a farmer
   - Try posting a new crop with an image
   - Check the console for detailed error messages









