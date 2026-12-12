-- =====================================================================
-- 02_load_data.sql  |  Run with psql from the folder that contains data/
--   psql "$DATABASE_URL" -f 02_load_data.sql
-- Supabase alternative: Table Editor > schema "raw" > Import CSV, in this
-- order: regions, customers, products, orders, order_items, returns.
-- =====================================================================
\copy raw.regions     FROM 'data/regions.csv'     WITH (FORMAT csv, HEADER true)
\copy raw.customers   FROM 'data/customers.csv'   WITH (FORMAT csv, HEADER true)
\copy raw.products    FROM 'data/products.csv'    WITH (FORMAT csv, HEADER true)
\copy raw.orders      FROM 'data/orders.csv'      WITH (FORMAT csv, HEADER true)
\copy raw.order_items FROM 'data/order_items.csv' WITH (FORMAT csv, HEADER true)
\copy raw.returns     FROM 'data/returns.csv'     WITH (FORMAT csv, HEADER true)

ANALYZE;
SELECT 'regions' AS tbl, count(*) FROM raw.regions
UNION ALL SELECT 'customers', count(*) FROM raw.customers
UNION ALL SELECT 'products', count(*) FROM raw.products
UNION ALL SELECT 'orders', count(*) FROM raw.orders
UNION ALL SELECT 'order_items', count(*) FROM raw.order_items
UNION ALL SELECT 'returns', count(*) FROM raw.returns;
