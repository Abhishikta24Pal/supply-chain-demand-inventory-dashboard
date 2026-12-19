-- BigQuery queries (sandbox). Dataset: supply_chain
-- Tables loaded from data/clean/*.csv with schema auto-detect.

-- 1. Sales by category
SELECT p.category,
       SUM(s.quantity) AS units,
       ROUND(SUM(s.quantity * s.unit_price)) AS revenue
FROM supply_chain.clean_sales s
JOIN supply_chain.clean_products p USING (product_id)
GROUP BY p.category
ORDER BY p.category;

-- 2. Forecast accuracy by category (MAE, MAPE, bias)
SELECT p.category,
       ROUND(AVG(ABS(f.forecast_qty - f.actual_qty)), 2) AS mae,
       ROUND(AVG(SAFE_DIVIDE(ABS(f.forecast_qty - f.actual_qty), NULLIF(f.actual_qty, 0))) * 100, 1) AS mape_pct,
       ROUND(SAFE_DIVIDE(SUM(f.forecast_qty) - SUM(f.actual_qty), SUM(f.actual_qty)) * 100, 1) AS bias_pct
FROM supply_chain.clean_forecast f
JOIN supply_chain.clean_products p USING (product_id)
GROUP BY p.category
ORDER BY p.category;

-- 3. Monthly demand with change vs previous month
WITH monthly AS (
  SELECT DATE_TRUNC(DATE(order_date), MONTH) AS month,
         SUM(quantity) AS units
  FROM supply_chain.clean_sales
  GROUP BY month
)
SELECT month,
       units,
       units - LAG(units) OVER (ORDER BY month) AS change_vs_prev_month
FROM monthly
ORDER BY month;