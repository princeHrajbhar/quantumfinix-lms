-- Sentinel rows from vacademy_devops/.../postgres-init-job.yaml (run against admin_core_service).
INSERT INTO level (id, level_name, status, created_at, updated_at) VALUES
  ('DEFAULT', 'Default', 'ACTIVE', now(), now()),
  ('INVITED', 'Invited', 'ACTIVE', now(), now())
ON CONFLICT (id) DO NOTHING;
INSERT INTO session (id, session_name, status, created_at, updated_at) VALUES
  ('DEFAULT', 'Default', 'ACTIVE', now(), now()),
  ('INVITED', 'Invited', 'ACTIVE', now(), now())
ON CONFLICT (id) DO NOTHING;
INSERT INTO groups (id, group_name, created_at, updated_at) VALUES
  ('DEFAULT', 'Default', now(), now())
ON CONFLICT (id) DO NOTHING;
