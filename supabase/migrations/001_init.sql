CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT UNIQUE NOT NULL,
  full_name TEXT,
  role TEXT NOT NULL CHECK (role IN ('admin','employee')) DEFAULT 'employee',
  avatar_url TEXT,
  department TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

-- Safe is_admin helper that bypasses RLS to avoid recursion
CREATE OR REPLACE FUNCTION is_admin(user_id UUID) RETURNS BOOLEAN
LANGUAGE plpgsql SECURITY DEFINER STABLE AS $$
BEGIN
  RETURN EXISTS (SELECT 1 FROM profiles WHERE id = user_id AND role = 'admin');
END; $$;

CREATE POLICY "own_profile_read" ON profiles FOR SELECT USING (auth.uid() = id);

-- Drop the recursive policy and recreate with safe helper
DROP POLICY IF EXISTS "admin_read_all" ON profiles;
CREATE POLICY "admin_read_all" ON profiles FOR SELECT
  USING (is_admin(auth.uid()));

-- Allow insert only for own profile with employee role (signUp upsert)
CREATE POLICY "own_profile_insert" ON profiles FOR INSERT
  WITH CHECK (auth.uid() = id AND role = 'employee');

-- Restrict update to prevent role changes
DROP POLICY IF EXISTS "own_profile_update" ON profiles;
CREATE POLICY "own_profile_update" ON profiles FOR UPDATE
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id AND role = (SELECT role FROM profiles WHERE id = auth.uid()));

CREATE OR REPLACE FUNCTION handle_new_user() RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER AS $$
BEGIN
  INSERT INTO profiles (id, email, full_name) VALUES (NEW.id, NEW.email, NEW.raw_user_meta_data->>'full_name')
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END; $$;
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION handle_new_user();
