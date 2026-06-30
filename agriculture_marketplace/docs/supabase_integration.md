# Supabase integration and local-to-DB migration

This document explains how to set up Supabase for this project and run the one-time migration that moves local SharedPreferences data into the Supabase database.

Prerequisites
- Supabase project created (https://app.supabase.com)
- `SUPABASE_URL` and `SUPABASE_ANON_KEY` set in `lib/config.dart`
- Supabase CLI or SQL editor access to apply migrations
- A Storage bucket named `crop-images` (see below)

1) Apply SQL migrations
- Apply the SQL files in the `migrations/` folder. The primary migration is `migrations/001_init.sql`.

Using the Supabase SQL editor:
- Open your project -> Database -> SQL Editor
- Paste the contents of `migrations/001_init.sql` and run

Using the Supabase CLI (optional):
```bash
supabase db push --file migrations/001_init.sql
```

2) Create Storage bucket for crop images
- In Supabase Console -> Storage -> Create a new bucket named `crop-images` (if not exists)
- Make it public if you want crop images to be served via public URLs

3) Running the migration helper
A helper script `lib/utils/migrate_local_to_supabase.dart` is provided to migrate local data stored in SharedPreferences into Supabase tables.

How it works
- `migrateProductsFromLocal()` migrates crops saved under the key `farmer_crops` into the `products` table
- `migrateFavoritesFromLocal()` migrates favorites saved under the key `favorites_list` into the `favorites` table
- `migrateLocalToSupabase()` runs both

When to run
- Initialize Supabase (the app's `main()` already calls `SupabaseService.initialize()` if keys are present)
- Sign in as a user (migration requires an authenticated user to set `farmer_id` and `user_id`)
- Run the helper from a debug screen or a short script

Example: temporary debug button
Add a button in a developer-only screen that calls:

```dart
import 'package:agriculture_marketplace/utils/migrate_local_to_supabase.dart';

// After Supabase is initialized and user is signed in:
await migrateLocalToSupabase();
```

Notes & safety
- The helper attempts to deduplicate products by title + price and preserves `image` metadata for local assets.
- The helper is idempotent but test on a staging Supabase project first.
- After verifying migration, you can remove or disable the helper from production builds.

Support
- If you want, I can add a developer-only screen to trigger the migration and show progress. Tell me if you want that UI added.
