-- =====================================================================
-- 04_roles.sql  |  Least-privilege roles. Run as the database owner.
-- CHANGE THE PASSWORDS and store them ONLY in n8n credentials.
-- =====================================================================
-- 1) Agent role: can ONLY read the analytics views.
DROP ROLE IF EXISTS analyst_agent;
CREATE ROLE analyst_agent LOGIN PASSWORD 'CHANGE_ME_agent' NOSUPERUSER NOCREATEDB NOCREATEROLE;

REVOKE ALL ON SCHEMA public, raw, ops FROM analyst_agent;
GRANT USAGE ON SCHEMA analytics TO analyst_agent;
GRANT SELECT ON ALL TABLES IN SCHEMA analytics TO analyst_agent;   -- views only live here
ALTER DEFAULT PRIVILEGES IN SCHEMA analytics GRANT SELECT ON TABLES TO analyst_agent;

-- Extra safety nets, enforced by the database itself:
ALTER ROLE analyst_agent SET default_transaction_read_only = on;
ALTER ROLE analyst_agent SET statement_timeout = '10s';
ALTER ROLE analyst_agent SET idle_in_transaction_session_timeout = '15s';
ALTER ROLE analyst_agent SET search_path = analytics;

-- 2) Logger role: used by n8n ONLY to write the audit tables (see 05).
DROP ROLE IF EXISTS n8n_logger;
CREATE ROLE n8n_logger LOGIN PASSWORD 'CHANGE_ME_logger' NOSUPERUSER NOCREATEDB NOCREATEROLE;
REVOKE ALL ON SCHEMA public, raw, analytics FROM n8n_logger;
