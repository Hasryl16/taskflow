-- Trigger to update task status when a completion is inserted
CREATE OR REPLACE FUNCTION update_task_status_on_completion()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER AS $$
BEGIN
  UPDATE tasks SET status = NEW.status, updated_at = NOW() WHERE id = NEW.task_id;
  RETURN NEW;
END; $$;

CREATE TRIGGER task_completion_status_sync
  AFTER INSERT ON task_completions
  FOR EACH ROW EXECUTE FUNCTION update_task_status_on_completion();
