-- Repeat purchase rate.
-- NOTE: Olist issues a new customer_id per order.
-- customer_unique_id is the real person. Using customer_id reports ~0%% repeat.

SELECT
  COUNT(*) AS total_customers,
  COUNT(*) FILTER (WHERE order_count > 1) AS repeat_customers,
  ROUND(100.0 * COUNT(*) FILTER (WHERE order_count > 1) / COUNT(*), 2) AS repeat_rate_pct
FROM (
  SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS order_count
  FROM public.olist_orders_dataset o
  JOIN public.olist_customers_dataset c ON c.customer_id = o.customer_id
  GROUP BY c.customer_unique_id
) sub;
