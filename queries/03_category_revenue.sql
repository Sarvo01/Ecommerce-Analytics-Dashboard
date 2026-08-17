-- Revenue vs order volume by category, with cumulative share.
-- Shows whether revenue is concentrated in a few categories.

SELECT
  COALESCE(t.product_category_name_english, p.product_category_name) AS category,
  COUNT(DISTINCT oi.order_id) AS orders,
  ROUND(SUM(oi.price)::numeric, 2) AS revenue,
  ROUND(100.0 * SUM(SUM(oi.price)) OVER (ORDER BY SUM(oi.price) DESC) / SUM(SUM(oi.price)) OVER (), 2) AS cumulative_pct
FROM public.olist_order_items_dataset oi
JOIN public.olist_products_dataset p ON p.product_id = oi.product_id
LEFT JOIN public.product_category_name_translation t
  ON t.product_category_name = p.product_category_name
GROUP BY 1
ORDER BY revenue DESC
LIMIT 20;
