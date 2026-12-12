-- =====================================================================
-- 05_ops_audit_tables.sql  |  Audit trail (Session 32/33)
-- Written by n8n with role n8n_logger (INSERT only). The agent cannot see
-- these tables.
-- =====================================================================
CREATE TABLE IF NOT EXISTS ops.audit_log (
    id             bigserial PRIMARY KEY,
    created_at     timestamptz NOT NULL DEFAULT now(),
    user_pseudonym text,                 -- hashed Slack user id, not a name
    channel        text,                 -- slack | web_chat | schedule
    question       text,
    generated_sql  text,
    status         text NOT NULL CHECK (status IN ('answered','blocked','failed')),
    row_count      integer,
    retries        smallint DEFAULT 0,
    model          text,
    tokens_in      integer,
    tokens_out     integer,
    cost_usd       numeric(10,6),
    duration_ms    integer,
    execution_id   text                  -- n8n execution id for tracing
);

CREATE TABLE IF NOT EXISTS ops.blocked_attempts (
    id             bigserial PRIMARY KEY,
    created_at     timestamptz NOT NULL DEFAULT now(),
    user_pseudonym text,
    question       text,
    attempted_sql  text,
    block_reason   text NOT NULL,        -- e.g. 'non-select', 'forbidden table', 'personal column'
    execution_id   text
);

GRANT USAGE ON SCHEMA ops TO n8n_logger;
GRANT INSERT ON ops.audit_log, ops.blocked_attempts TO n8n_logger;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA ops TO n8n_logger;
