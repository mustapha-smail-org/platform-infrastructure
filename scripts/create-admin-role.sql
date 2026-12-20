-- Gives the back office its database login. Grants live in catalog Flyway (V11),
-- which also creates the role NOLOGIN; this only enables login. Idempotent.
-- Fails if admin_password is not set.
--
--   psql "$PRIVILEGED_DSN" -v ON_ERROR_STOP=1 -v admin_password="$ADMIN_DB_PASSWORD" \
--        -f scripts/create-admin-role.sql
SELECT 'CREATE ROLE paname_admin' WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'paname_admin')
\gexec

ALTER ROLE paname_admin WITH LOGIN CONNECTION LIMIT 10 PASSWORD :'admin_password';
