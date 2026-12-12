# Data Dictionary: NileMart (fictional Egyptian online store)

Currency: **EGP**. Data period: 2025-11-19 to 2026-11-19 (12 months). The agent may query **only** the `analytics` views below. Base tables in schema `raw` hold personal data and are never exposed.

## Business definitions (use these exact rules)

| Term | Definition |
|---|---|
| **Revenue** | `SUM(line_total)` from `v_order_items` where `order_status = 'completed'`. Excludes shipping. |
| **Net revenue** | Revenue minus `SUM(refund_amount)` from `v_returns` for the same period. |
| **Gross profit** | `SUM(line_profit)` where `order_status = 'completed'`. |
| **Orders (count)** | `COUNT(DISTINCT order_id)` with `status = 'completed'` unless the user asks for all orders. |
| **Average order value (AOV)** | Revenue / number of completed orders (use `v_order_items`). |
| **Cancellation rate** | Cancelled orders / all orders in the period (from `v_orders`). |
| **Return rate** | Returned items / items sold (`v_returns` vs `v_order_items`, completed orders). |
| **Active customer** | Customer with at least one completed order in the period. |
| **This month / last month / last quarter** | Calendar periods relative to today's date, which is given in the prompt. |
| **Status meaning** | `pending` = placed, not shipped; `shipped` = on the way; `completed` = delivered; `cancelled` = never delivered. |

## analytics.v_orders (one row per order)

| Column | Type | Description |
|---|---|---|
| order_id | integer | Unique order number |
| customer_id | integer | Customer number (no name or contact details) |
| order_date | date | Day the order was placed |
| order_month | date | First day of the order's month (for monthly grouping) |
| status | text | pending, shipped, completed, cancelled |
| payment_method | text | cash_on_delivery, card, mobile_wallet, instapay |
| region_name | text | Customer's region: Cairo, Giza, Alexandria, Nile Delta, Suez Canal, Upper Egypt, Red Sea & Sinai |
| items_count | integer | Total units in the order |
| items_total | numeric | Sum of item lines after discounts, EGP |
| shipping_fee | numeric | Delivery fee charged, EGP (0 for big orders) |
| order_total | numeric | items_total + shipping_fee, EGP |

## analytics.v_order_items (one row per product line in an order)

| Column | Type | Description |
|---|---|---|
| order_item_id | integer | Unique line number |
| order_id | integer | Order this line belongs to |
| order_date, order_month | date | As in v_orders |
| order_status | text | Status of the parent order (filter `'completed'` for revenue) |
| product_id, product_name, category | | Product details. Categories: Electronics, Home & Kitchen, Fashion, Beauty, Sports, Stationery & Books |
| quantity | integer | Units bought |
| unit_price | numeric | Price per unit charged at order time, EGP |
| discount_pct | numeric | Discount on this line, 0 to 100 |
| line_total | numeric | quantity x unit_price after discount, EGP (**revenue figure**) |
| line_cost | numeric | quantity x unit cost, EGP |
| line_profit | numeric | line_total minus line_cost, EGP |
| region_name | text | Customer's region |
| customer_id | integer | Customer number |

## analytics.v_customers_safe (one row per customer, no personal data)

| Column | Type | Description |
|---|---|---|
| customer_id | integer | Customer number |
| region_name | text | Region |
| signup_date | date | Day the customer registered |
| segment | text | Regular or VIP |

## analytics.v_products (one row per product)

| Column | Type | Description |
|---|---|---|
| product_id, product_name, category | | Product details |
| unit_price | numeric | Current list price, EGP (past orders may show older prices in `v_order_items.unit_price`) |
| unit_cost | numeric | Cost to the store, EGP |
| is_active | boolean | false = discontinued |

## analytics.v_returns (one row per returned product line)

| Column | Type | Description |
|---|---|---|
| return_id | integer | Unique return number |
| order_item_id, order_id | integer | The returned line and its order |
| return_date, return_month | date | Day of return and its month |
| reason | text | Damaged on arrival, Wrong item received, Not as described, Changed mind, Defective product |
| refund_amount | numeric | Money refunded, EGP |
| product_id, product_name, category, region_name | | Product and region details |

## How the tables relate

`v_orders.order_id` = `v_order_items.order_id` · `v_order_items.product_id` = `v_products.product_id` · `v_orders.customer_id` = `v_customers_safe.customer_id` · `v_returns.order_item_id` = `v_order_items.order_item_id`.

## SQL rules for the agent (put in the system prompt)

- Query only the five `analytics.v_*` views; never anything else.
- SELECT only, one statement, always add a sensible `LIMIT` (max 100 rows).
- Revenue questions: filter `order_status = 'completed'` unless told otherwise.
- Use `order_month` for monthly trends; ISO dates (`YYYY-MM-DD`) for ranges.
- Always state the data period used in the answer.
- Names, emails and phone numbers do not exist in this data; if asked, say they are not available.

## Personal data kept out of the agent's reach (for the guardrail demo)

`raw.customers.full_name`, `raw.customers.email`, `raw.customers.phone`. They exist on purpose so the team can prove the agent cannot reach them.
