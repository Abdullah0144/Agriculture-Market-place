# 🚀 Simple Step-by-Step Supabase Setup Guide

Follow these steps one by one to set up your Supabase backend. Don't worry, it's easier than it looks!

---

## 📋 Step 1: Create a Supabase Account (5 minutes)

1. **Go to** https://supabase.com
2. **Click** "Start your project" or "Sign Up"
3. **Sign up** with your email (or use GitHub/Google)
4. **Verify** your email if needed

✅ **Done when:** You can log into Supabase dashboard

---

## 📋 Step 2: Create a New Project (5 minutes)

1. **Click** the green "New Project" button
2. **Fill in the form:**
   - **Name:** `agriculture-marketplace` (or any name you like)
   - **Database Password:** Create a strong password (SAVE THIS! You'll need it)
   - **Region:** Choose the one closest to you
3. **Click** "Create new project"
4. **Wait** 2-3 minutes for it to set up (you'll see a loading screen)

✅ **Done when:** You see your project dashboard

---

## 📋 Step 3: Get Your API Keys (2 minutes)

1. **In your project**, look at the left sidebar
2. **Click** on "Settings" (gear icon at the bottom)
3. **Click** on "API" in the settings menu
4. **You'll see two important things:**
   - **Project URL** - looks like: `https://xxxxx.supabase.co`
   - **anon public key** - a long string starting with `eyJhbG...`

5. **Copy both** of these (click the copy button next to each)

✅ **Done when:** You have both keys copied

---

## 📋 Step 4: Add Keys to Your App (3 minutes)

1. **Open** your project in your code editor
2. **Find** the file: `lib/config.dart`
3. **Look for** these lines (around line 8-9):
   ```dart
   const String? SUPABASE_URL = null;
   const String? SUPABASE_ANON_KEY = null;
   ```

4. **Replace** `null` with your actual keys:
   ```dart
   const String? SUPABASE_URL = 'https://xxxxx.supabase.co';  // Paste your Project URL here
   const String? SUPABASE_ANON_KEY = 'eyJhbG...';  // Paste your anon key here
   ```

5. **Save** the file (Ctrl+S or Cmd+S)

✅ **Done when:** Your keys are saved in config.dart

---

## 📋 Step 5: Create Database Tables (10 minutes)

1. **In Supabase**, click on "SQL Editor" in the left sidebar
2. **Click** "New query" button
3. **Open** your project folder and find: `migrations/001_init.sql`
4. **Copy ALL the text** from that file (Ctrl+A, then Ctrl+C)
5. **Paste** it into the SQL Editor in Supabase
6. **Click** the green "Run" button (or press Ctrl+Enter)
7. **Wait** a few seconds - you should see "Success" message

8. **Now do the same** for the second file:
   - **Click** "New query" again
   - **Open** `migrations/002_supabase_rls.sql`
   - **Copy ALL** the text
   - **Paste** into SQL Editor
   - **Click** "Run"

✅ **Done when:** Both migrations show "Success"

---

## 📋 Step 6: Set Up Image Storage (5 minutes)

1. **In Supabase**, click on "Storage" in the left sidebar
2. **Click** "Create a new bucket" button (skip if `crop-images` already exists)
3. **Fill in:**
   - **Name:** `crop-images` (must be exactly this)
   - **Public bucket:** Turn this ON (toggle switch)
4. **Click** "Create bucket"

5. **Now set permissions:**
   - **Click** on "Policies" tab
   - **Click** "New Policy"
   - **Select** "For full customization"
   - **Name:** `Allow authenticated uploads`
   - **Policy definition:** Copy and paste this:
   ```sql
   (bucket_id = 'crop-images'::text)
   ```
   - **Allowed operation:** Check "INSERT"
   - **Target roles:** Select "authenticated"
   - **Click** "Review" then "Save policy"

✅ **Done when:** Bucket is created and policy is saved

---

## 📋 Step 7: Test Your Setup (5 minutes)

1. **Run your Flutter app:**
   ```bash
   flutter run
   ```

2. **Try to sign up:**
   - Open the app
   - Go to sign up screen
   - Create a test account
   - Click "Sign Up"

3. **Check if it worked:**
   - **In Supabase**, go to "Authentication" → "Users"
   - **You should see** your new user account!

✅ **Done when:** You can create a user and see it in Supabase

---

## 🎉 You're Done!

Your Supabase backend is now set up! The app can now:
- ✅ Store users in the cloud
- ✅ Save products/crops
- ✅ Manage shopping carts
- ✅ Handle orders
- ✅ Store chat messages

---

## ❓ Troubleshooting

### Problem: "Supabase not initialized" error
**Solution:** 
- Check that you added the keys in `config.dart`
- Make sure you saved the file
- Restart your app

### Problem: "Row Level Security" error
**Solution:**
- Make sure you ran BOTH migration files (001 and 002)
- Check that migration 002 completed successfully

### Problem: Can't upload images
**Solution:**
- Make sure the bucket is named exactly `crop-images`
- Make sure the bucket is set to "Public"
- Check that you created the upload policy

### Problem: Can't see tables
**Solution:**
- Go to "Table Editor" in Supabase
- You should see: products, orders, carts, etc.
- If not, re-run migration 001

---

## 📞 Need Help?

1. Check the error message in your app
2. Look at Supabase dashboard → "Logs" for errors
3. Make sure all steps above are completed
4. Check `SUPABASE_SETUP.md` for more details

---

## 🎯 Quick Checklist

Before you start coding, make sure:
- [ ] Supabase account created
- [ ] Project created
- [ ] API keys copied
- [ ] Keys added to `config.dart`
- [ ] Migration 001 run successfully
- [ ] Migration 002 run successfully
- [ ] Storage bucket created
- [ ] Test user created successfully

**All checked? You're ready to go! 🚀**









