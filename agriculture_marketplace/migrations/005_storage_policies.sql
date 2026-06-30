-- Storage Bucket and Policies for Crop Images
-- Run this in your Supabase SQL Editor (Dashboard > SQL Editor > New query)

-- Note: The bucket "crop-images" should already exist.
-- If not, create it via the Supabase Dashboard:
-- 1. Go to Storage in your Supabase Dashboard
-- 2. Click "Create a new bucket"
-- 3. Name: crop-images
-- 4. Toggle "Public bucket" ON
-- 5. Click "Create bucket"

-- After creating the bucket (or if it exists), run these policies:

-- Drop existing policies if they exist (to avoid conflicts)
DROP POLICY IF EXISTS "Allow authenticated uploads" ON storage.objects;
DROP POLICY IF EXISTS "Allow public read access" ON storage.objects;
DROP POLICY IF EXISTS "Allow users to update own images" ON storage.objects;
DROP POLICY IF EXISTS "Allow users to delete own images" ON storage.objects;

-- Policy 1: Allow authenticated users to upload images
CREATE POLICY "Allow authenticated uploads"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'crop-images'
);

-- Policy 2: Allow public read access to all crop images
CREATE POLICY "Allow public read access"
ON storage.objects FOR SELECT
TO public
USING (
  bucket_id = 'crop-images'
);

-- Policy 3: Allow users to update their own images
CREATE POLICY "Allow users to update own images"
ON storage.objects FOR UPDATE
TO authenticated
USING (
  bucket_id = 'crop-images' AND
  (storage.foldername(name))[1] = auth.uid()::text
)
WITH CHECK (
  bucket_id = 'crop-images'
);

-- Policy 4: Allow users to delete their own images
CREATE POLICY "Allow users to delete own images"
ON storage.objects FOR DELETE
TO authenticated
USING (
  bucket_id = 'crop-images' AND
  (storage.foldername(name))[1] = auth.uid()::text
);

-- Verify policies were created
-- SELECT * FROM pg_policies WHERE tablename = 'objects';
