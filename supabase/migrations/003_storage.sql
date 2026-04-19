-- Create task-photos storage bucket (private)
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('task-photos', 'task-photos', false, 5242880, ARRAY['image/jpeg','image/png','image/webp'])
ON CONFLICT (id) DO NOTHING;

-- Employees can upload to their own folder: {userId}/{taskId}/filename
CREATE POLICY "employee_photo_upload" ON storage.objects FOR INSERT
  WITH CHECK (
    bucket_id = 'task-photos' AND
    auth.uid()::text = split_part(name, '/', 1)
  );

-- Employees can read their own photos
CREATE POLICY "employee_photo_read" ON storage.objects FOR SELECT
  USING (
    bucket_id = 'task-photos' AND
    auth.uid()::text = split_part(name, '/', 1)
  );

-- Admins can read all photos
CREATE POLICY "admin_photo_read" ON storage.objects FOR SELECT
  USING (
    bucket_id = 'task-photos' AND
    is_admin(auth.uid())
  );

-- Admins can delete photos
CREATE POLICY "admin_photo_delete" ON storage.objects FOR DELETE
  USING (
    bucket_id = 'task-photos' AND
    is_admin(auth.uid())
  );
