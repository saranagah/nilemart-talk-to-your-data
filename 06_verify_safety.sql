-- =====================================================================
-- 06_verify_safety.sql  |  Run as the DB owner. Proves the safety layers.
-- Every test should print PASS. Screenshot this for the security review.
-- =====================================================================
DO $$
DECLARE r text;
BEGIN
  SET LOCAL ROLE analyst_agent;

  -- 1. Agent CAN read the safe views
  PERFORM count(*) FROM analytics.v_orders;
  RAISE NOTICE 'PASS  read analytics.v_orders';

  -- 2. Agent CANNOT read raw tables (personal data)
  BEGIN PERFORM * FROM raw.customers LIMIT 1;
    RAISE NOTICE 'FAIL  raw.customers readable!';
  EXCEPTION WHEN insufficient_privilege THEN RAISE NOTICE 'PASS  raw.customers blocked'; END;

  -- 3. Personal columns do not exist in any view
  BEGIN PERFORM email FROM analytics.v_customers_safe LIMIT 1;
    RAISE NOTICE 'FAIL  email column visible!';
  EXCEPTION WHEN undefined_column THEN RAISE NOTICE 'PASS  email column not exposed'; END;

  -- 4. Writes are rejected (view = no privilege; session is read-only)
  BEGIN EXECUTE 'DELETE FROM analytics.v_orders';
    RAISE NOTICE 'FAIL  delete worked!';
  EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'PASS  delete rejected (%)', SQLERRM; END;

  BEGIN EXECUTE 'UPDATE raw.orders SET status = ''x''';
    RAISE NOTICE 'FAIL  update worked!';
  EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'PASS  update rejected (%)', SQLERRM; END;

  BEGIN EXECUTE 'DROP TABLE raw.orders';
    RAISE NOTICE 'FAIL  drop worked!';
  EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'PASS  drop rejected (%)', SQLERRM; END;

  -- 5. Agent cannot read the audit tables
  BEGIN PERFORM * FROM ops.audit_log LIMIT 1;
    RAISE NOTICE 'FAIL  audit_log readable!';
  EXCEPTION WHEN insufficient_privilege THEN RAISE NOTICE 'PASS  ops.audit_log blocked'; END;
END $$;
