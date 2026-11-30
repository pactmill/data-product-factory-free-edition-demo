-- Named KPI for S1 consume (Catalog Explorer + SQL warehouse)
-- Open orders = lifecycle not yet terminal (placed | paid | shipped)
-- Expect grain: order_id level; KPI rolls up counts and sum of total_cents

-- Open order count + value
SELECT
  COUNT(*) AS open_order_count,
  SUM(total_cents) AS open_orders_total_cents
FROM dpf_demo.customer_order_facts
WHERE status IN ('placed', 'paid', 'shipped');
-- Expected with demo seed: open_order_count = 4, open_orders_total_cents = 4599+12999+8999+7500 = 34097

-- Daily open-order value (supporting chart / Genie caption)
SELECT
  DATE(updated_at) AS order_day,
  status,
  COUNT(*) AS order_count,
  SUM(total_cents) AS total_cents
FROM dpf_demo.customer_order_facts
WHERE status IN ('placed', 'paid', 'shipped')
GROUP BY DATE(updated_at), status
ORDER BY order_day, status;
