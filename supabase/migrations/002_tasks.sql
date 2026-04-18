CREATE TABLE IF NOT EXISTS tasks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  description TEXT,
  assigned_to UUID REFERENCES auth.users(id),
  created_by UUID NOT NULL REFERENCES auth.users(id),
  status TEXT NOT NULL CHECK (status IN ('pending','success','failed')) DEFAULT 'pending',
  requires_photo BOOLEAN DEFAULT false,
  due_date TIMESTAMPTZ,
  qr_code TEXT UNIQUE NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  is_deleted BOOLEAN DEFAULT false
);
CREATE INDEX IF NOT EXISTS idx_tasks_assigned ON tasks(assigned_to) WHERE is_deleted = false;
CREATE INDEX IF NOT EXISTS idx_tasks_qr ON tasks(qr_code);

CREATE TABLE IF NOT EXISTS task_completions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  task_id UUID NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
  completed_by UUID NOT NULL REFERENCES auth.users(id),
  photo_urls TEXT[] DEFAULT '{}',
  notes TEXT,
  status TEXT NOT NULL CHECK (status IN ('success','failed')),
  completed_at TIMESTAMPTZ DEFAULT NOW(),
  synced_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE task_completions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "admin_tasks_all" ON tasks FOR ALL
  USING (EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'));
CREATE POLICY "employee_tasks_read" ON tasks FOR SELECT
  USING (assigned_to = auth.uid() AND is_deleted = false);
CREATE POLICY "admin_completions_read" ON task_completions FOR SELECT
  USING (EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'));
CREATE POLICY "employee_completions_insert" ON task_completions FOR INSERT
  WITH CHECK (completed_by = auth.uid()
    AND EXISTS (SELECT 1 FROM tasks t WHERE t.id = task_id AND t.assigned_to = auth.uid()));
CREATE POLICY "employee_completions_read_own" ON task_completions FOR SELECT
  USING (completed_by = auth.uid());

CREATE OR REPLACE FUNCTION get_completion_stats(p_start DATE, p_end DATE, p_bucket TEXT)
RETURNS TABLE(bucket_date DATE, success_count INT, failed_count INT)
LANGUAGE plpgsql SECURITY DEFINER AS $$
BEGIN
  RETURN QUERY SELECT date_trunc(p_bucket, completed_at)::date AS bucket_date,
    COUNT(*) FILTER (WHERE status='success')::int,
    COUNT(*) FILTER (WHERE status='failed')::int
  FROM task_completions
  WHERE completed_at::date BETWEEN p_start AND p_end
  GROUP BY 1 ORDER BY 1;
END; $$;
