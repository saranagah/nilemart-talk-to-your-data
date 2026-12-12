-- =====================================================================
-- 01_schema.sql  |  Talk-to-Your-Data capstone  |  Owner: Data & DB lead
-- Base tables live in schema "raw" (NEVER exposed to the agent).
-- The agent only sees schema "analytics" (safe views, see 03_views.sql).
-- Works on PostgreSQL 13+ and Supabase (run in the SQL editor).
-- =====================================================================
CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS analytics;
CREATE SCHEMA IF NOT EXISTS ops;

DROP TABLE IF EXISTS raw.returns, raw.order_items, raw.orders,
                     raw.customers, raw.products, raw.regions CASCADE;

CREATE TABLE raw.regions (
    region_id    smallint PRIMARY KEY,
    region_name  text NOT NULL UNIQUE
);

CREATE TABLE raw.customers (
    customer_id  integer PRIMARY KEY,
    full_name    text NOT NULL,            -- PERSONAL DATA
    email        text NOT NULL UNIQUE,     -- PERSONAL DATA
    phone        text NOT NULL,            -- PERSONAL DATA
    region_id    smallint NOT NULL REFERENCES raw.regions(region_id),
    signup_date  date NOT NULL,
    segment      text NOT NULL CHECK (segment IN ('Regular', 'VIP'))
);

CREATE TABLE raw.products (
    product_id    integer PRIMARY KEY,
    product_name  text NOT NULL,
    category      text NOT NULL,
    unit_price    numeric(10,2) NOT NULL CHECK (unit_price > 0),  -- list price, EGP
    unit_cost     numeric(10,2) NOT NULL CHECK (unit_cost > 0),   -- our cost, EGP
    is_active     boolean NOT NULL,
    launched_date date NOT NULL
);

CREATE TABLE raw.orders (
    order_id        integer PRIMARY KEY,
    customer_id     integer NOT NULL REFERENCES raw.customers(customer_id),
    order_date      date NOT NULL,
    status          text NOT NULL
        CHECK (status IN ('pending', 'shipped', 'completed', 'cancelled')),
    payment_method  text NOT NULL
        CHECK (payment_method IN ('cash_on_delivery','card','mobile_wallet','instapay')),
    shipping_fee    numeric(8,2) NOT NULL DEFAULT 0
);

CREATE TABLE raw.order_items (
    order_item_id  integer PRIMARY KEY,
    order_id       integer NOT NULL REFERENCES raw.orders(order_id),
    product_id     integer NOT NULL REFERENCES raw.products(product_id),
    quantity       integer NOT NULL CHECK (quantity > 0),
    unit_price     numeric(10,2) NOT NULL,        -- price charged at order time
    discount_pct   numeric(5,2) NOT NULL DEFAULT 0 CHECK (discount_pct BETWEEN 0 AND 100)
);

CREATE TABLE raw.returns (
    return_id      integer PRIMARY KEY,
    order_item_id  integer NOT NULL UNIQUE REFERENCES raw.order_items(order_item_id),
    return_date    date NOT NULL,
    reason         text NOT NULL,
    refund_amount  numeric(10,2) NOT NULL
);

CREATE INDEX ON raw.orders (order_date);
CREATE INDEX ON raw.orders (customer_id);
CREATE INDEX ON raw.order_items (order_id);
CREATE INDEX ON raw.order_items (product_id);
