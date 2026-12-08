-- Roles from vacademy_devops/.../postgres-init-job.yaml (run against auth_service).
INSERT INTO roles (id, role_name, created_at, updated_at)
SELECT gen_random_uuid()::text, rn, now(), now()
FROM (VALUES ('ADMIN'),('TEACHER'),('EVALUATOR'),('STUDENT'),('COURSE_CREATOR'),('ASSESSMENT_CREATOR')) AS t(rn)
ON CONFLICT (role_name) DO NOTHING;
