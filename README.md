# NileMart Talk-to-Your-Data

Ask business questions in plain language and get answers from a PostgreSQL store database. NileMart is a fictional Egyptian online store, and all amounts are in EGP.

**[Open the sales dashboard](https://saranagah.github.io/nilemart-talk-to-your-data/nilemart_dashboard.html)** (load CSV exports of the analytics views).

## How it works
1. A user asks a question.
2. An n8n agent turns it into a single `SELECT` statement.
3. The query runs only against the safe views.
4. The answer states the data period, and the request is logged.

## Database layout
| Schema | Contents | Agent access |
|---|---|---|
| `raw` | Base tables, including personal data | None |
| `analytics` | `v_orders`, `v_order_items`, `v_customers_safe`, `v_products`, `v_returns` | Read only |
| `ops` | `audit_log`, `blocked_attempts` | None |

## Safety
- No view exposes names, emails or phone numbers.
- The `analyst_agent` role is read-only, with a 10-second query timeout.
- The `n8n_logger` role can only insert into the audit tables.
- `06_verify_safety.sql` tests these rules.

## Setup
1. Run `01_schema.sql`.
2. Load the CSV files with `02_load_data.sql` (expects a `data/` folder).
3. Run `03_views.sql`, then `04_roles.sql` (change the passwords first), then `05_ops_audit_tables.sql`.
4. Run `06_verify_safety.sql`. Every test should print `PASS`.

## Example questions
- What was the revenue last month?
- Which category has the highest gross profit?
- What is the cancellation rate by region?

Business definitions and SQL rules are in [`data_dictionary.md`](data_dictionary.md).
