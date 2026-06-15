-- Initial database setup
-- This script will be executed when the database is first created

-- Create extensions if needed
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Set timezone
SET timezone = 'UTC';

-- Create exporter user for postgres-exporter (Prometheus metrics)
-- Change the password to match your POSTGRES_EXPORTER_PASSWORD in .env
DO $$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 'exporter') THEN
    CREATE USER exporter WITH PASSWORD 'exporter_secret_change_me';
  END IF;
END
$$;

-- GRANT CONNECT is done per-database (set POSTGRES_DB in .env)
-- To grant manually: GRANT CONNECT ON DATABASE <your_db> TO exporter;
GRANT pg_monitor TO exporter;
