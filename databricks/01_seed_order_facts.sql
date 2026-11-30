-- Seed curated order facts matching compiler/fixtures/customer_order_facts.odcs.yaml
-- Grain: one row per order_id
-- Columns: order_id, customer_id, status, total_cents, updated_at
--
-- Free Edition: USE CATALOG your workspace default catalog (often `main` or workspace name).
-- Adjust catalog/schema names if your metastore differs.

CREATE SCHEMA IF NOT EXISTS dpf_demo
COMMENT 'Pactmill Free Edition demo — customer order facts';

CREATE TABLE IF NOT EXISTS dpf_demo.customer_order_facts (
  order_id STRING NOT NULL COMMENT 'Stable order identifier',
  customer_id STRING NOT NULL COMMENT 'Pseudonymous customer key',
  status STRING NOT NULL COMMENT 'Order lifecycle status: placed|paid|shipped|delivered|cancelled',
  total_cents INT NOT NULL COMMENT 'Order total in cents (>= 0)',
  updated_at TIMESTAMP NOT NULL COMMENT 'Last update timestamp UTC'
)
USING DELTA
COMMENT 'One row per order_id — matches ODCS customer_order_facts';

-- Idempotent demo seed (overwrite small demo set)
DELETE FROM dpf_demo.customer_order_facts;

INSERT INTO dpf_demo.customer_order_facts (order_id, customer_id, status, total_cents, updated_at)
VALUES
  ('ord-1001', 'cust-42', 'placed',    4599,  TIMESTAMP('2026-11-28 10:00:00')),
  ('ord-1002', 'cust-17', 'paid',      12999, TIMESTAMP('2026-11-28 14:30:00')),
  ('ord-1003', 'cust-42', 'shipped',   8999,  TIMESTAMP('2026-11-29 09:15:00')),
  ('ord-1004', 'cust-88', 'delivered', 2100,  TIMESTAMP('2026-11-29 16:45:00')),
  ('ord-1005', 'cust-17', 'cancelled', 0,     TIMESTAMP('2026-11-30 08:00:00')),
  ('ord-1006', 'cust-55', 'placed',    7500,  TIMESTAMP('2026-11-30 11:20:00'));

-- Optional sanity checks aligned with ODCS quality rules (not Great Expectations)
-- SELECT COUNT(*) AS n, COUNT(DISTINCT order_id) AS uniq FROM dpf_demo.customer_order_facts;
-- SELECT * FROM dpf_demo.customer_order_facts WHERE total_cents < 0 OR status NOT IN ('placed','paid','shipped','delivered','cancelled');
