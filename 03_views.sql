-- =====================================================================
-- 03_views.sql  |  Safe views = the ONLY objects the agent can query.
-- No view exposes full_name, email or phone.
-- Views run with the owner's rights, so the agent's role needs no access
-- to the raw tables at all.
-- Business definitions are repeated in data_dictionary.md.
-- =====================================================================
CREATE OR REPLACE VIEW analytics.v_customers_safe AS
SELECT c.customer_id,
       r.region_name,
       c.signup_date,
       c.segment
FROM raw.customers c
JOIN raw.regions r USING (region_id);

CREATE OR REPLACE VIEW analytics.v_products AS
SELECT product_id, product_name, category, unit_price, unit_cost, is_active
FROM raw.products;

-- One row per order. order_total = items after discount + shipping_fee.
CREATE OR REPLACE VIEW analytics.v_orders AS
SELECT o.order_id,
       o.customer_id,
       o.order_date,
       date_trunc('month', o.order_date)::date AS order_month,
       o.status,
       o.payment_method,
       r.region_name,
       x.items_count,
       x.items_total,
       o.shipping_fee,
       x.items_total + o.shipping_fee AS order_total
FROM raw.orders o
JOIN raw.customers c ON c.customer_id = o.customer_id
JOIN raw.regions  r ON r.region_id   = c.region_id
JOIN (SELECT order_id,
             sum(quantity)::int AS items_count,
             round(sum(quantity * unit_price * (1 - discount_pct / 100.0)), 2) AS items_total
      FROM raw.order_items GROUP BY order_id) x ON x.order_id = o.order_id;

-- One row per product line. line_total is the revenue figure to use.
CREATE OR REPLACE VIEW analytics.v_order_items AS
SELECT i.order_item_id,
       i.order_id,
       o.order_date,
       date_trunc('month', o.order_date)::date AS order_month,
       o.status        AS order_status,
       i.product_id,
       p.product_name,
       p.category,
       i.quantity,
       i.unit_price,
       i.discount_pct,
       round(i.quantity * i.unit_price * (1 - i.discount_pct / 100.0), 2) AS line_total,
       round(i.quantity * p.unit_cost, 2) AS line_cost,
       round(i.quantity * i.unit_price * (1 - i.discount_pct / 100.0)
             - i.quantity * p.unit_cost, 2) AS line_profit,
       r.region_name,
       o.customer_id
FROM raw.order_items i
JOIN raw.orders    o ON o.order_id = i.order_id
JOIN raw.products  p ON p.product_id = i.product_id
JOIN raw.customers c ON c.customer_id = o.customer_id
JOIN raw.regions   r ON r.region_id = c.region_id;

CREATE OR REPLACE VIEW analytics.v_returns AS
SELECT t.return_id,
       t.order_item_id,
       t.return_date,
       date_trunc('month', t.return_date)::date AS return_month,
       t.reason,
       t.refund_amount,
       vi.order_id,
       vi.product_id,
       vi.product_name,
       vi.category,
       vi.region_name
FROM raw.returns t
JOIN analytics.v_order_items vi USING (order_item_id);
