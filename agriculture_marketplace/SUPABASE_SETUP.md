# Supabase Backend Setup Guide

This guide will help you set up the Supabase backend for the Agriculture Marketplace application.

## Prerequisites

1. A Supabase account (sign up at https://supabase.com)
2. A new Supabase project created

## Step 1: Create a Supabase Project

1. Go to https://app.supabase.com
2. Click "New Project"
3. Fill in your project details:
   - Project name: `agriculture-marketplace` (or your preferred name)
   - Database password: (choose a strong password and save it)
   - Region: (choose the closest region to your users)
4. Click "Create new project" and wait for it to be set up

## Step 2: Get Your API Keys

1. In your Supabase project dashboard, go to **Settings** → **API**
2. Copy the following values:
   - **Project URL** (e.g., `https://xxxxx.supabase.co`)
   - **anon/public key** (starts with `eyJhbGci...`)

## Step 3: Configure Your Flutter App

1. Open `lib/config.dart`
2. Replace the `null` values with your Supabase credentials:

```dart
const String? SUPABASE_URL = 'https://your-project.supabase.co';
const String? SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...';
```

## Step 4: Run Database Migrations

1. In your Supabase project dashboard, go to **SQL Editor**
2. Click "New query"
3. Copy and paste the contents of `migrations/001_init.sql`
4. Click "Run" to execute the migration
5. Wait for it to complete successfully
6. Now run `migrations/002_supabase_rls.sql` to set up Row Level Security policies

## Step 5: Set Up Storage Bucket

1. In your Supabase project dashboard, go to **Storage**
2. Click "Create a new bucket" (skip if `crop-images` already exists)
3. Name it: `crop-images`
4. Set it to **Public bucket** (so images can be accessed via URL)
5. Click "Create bucket"
6. (Optional) Go to **Policies** tab and add a policy to allow authenticated users to upload:

```sql
-- Allow authenticated users to upload
CREATE POLICY "Authenticated users can upload crop images"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'crop-images');

-- Allow public read access
CREATE POLICY "Public can view crop images"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'crop-images');
```

## Step 6: Initialize Supabase in Your App

Update your `lib/main.dart` to initialize Supabase:

```dart
import 'services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await SupabaseService.initialize();
  
  // ... rest of your initialization code
  
  runApp(MyApp(...));
}
```

## Step 7: Update Your Providers

You'll need to update your providers to use the Supabase services instead of local storage. The services are ready to use:

- `AuthService` - for authentication
- `ProductService` - for managing products/crops
- `DatabaseService` - for cart and favorites
- `OrderService` - for managing orders
- `ChatService` - for messaging

## Testing the Setup

1. Run your Flutter app
2. Try signing up a new user
3. Check your Supabase dashboard → **Authentication** → **Users** to see if the user was created
4. Try creating a product as a farmer
5. Check **Table Editor** → **products** to see if the product was created

## Troubleshooting

### "Supabase not initialized" error
- Make sure you've called `SupabaseService.initialize()` in `main()` before `runApp()`
- Check that your `SUPABASE_URL` and `SUPABASE_ANON_KEY` are set correctly in `config.dart`

### "Row Level Security" errors
- Make sure you've run `migrations/002_supabase_rls.sql` to set up RLS policies
- Check that the user is authenticated before making requests

### Image upload issues
- Make sure the `crop-images` storage bucket exists and is public
- Check that storage policies allow uploads for authenticated users

### Database connection errors
- Verify your Supabase project is active (not paused)
- Check that your API keys are correct
- Ensure your internet connection is working

## Next Steps

1. Update your `AuthProvider` to use `AuthService` instead of SharedPreferences
2. Update your `ProductProvider` to use `ProductService` instead of `CropDBLayer`
3. Update your `CartProvider` and `OrdersProvider` to use the respective services
4. Test all features end-to-end

## Security Notes

- Never commit your Supabase keys to version control
- Use environment variables or a secrets management system in production
- The `anon` key is safe to use in client-side code (it's protected by RLS)
- For server-side operations, use the `service_role` key (keep it secret!)

## Additional Resources

- [Supabase Documentation](https://supabase.com/docs)
- [Supabase Flutter Guide](https://supabase.com/docs/reference/dart/introduction)
- [Row Level Security Guide](https://supabase.com/docs/guides/auth/row-level-security)









