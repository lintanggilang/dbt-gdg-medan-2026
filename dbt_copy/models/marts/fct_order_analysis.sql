-- models/marts/fct_order_analysis.sql
WITH order_revenue AS (
  SELECT
    order_id,
    SUM(quantity * price) AS order_revenue
  FROM {{ ref('stg_order_items') }}
  GROUP BY order_id
),

orders AS (
  SELECT
    order_id,
    DATE_TRUNC(order_date, MONTH) AS month,
    channel
  FROM {{ ref('stg_orders') }}
)
SELECT
  o.month,
  o.channel,
  SUM(or_rev.order_revenue) AS total_revenue,
  COUNT(DISTINCT o.order_id) AS total_orders,
  SAFE_DIVIDE(SUM(or_rev.order_revenue), COUNT(DISTINCT o.order_id)) AS aov
FROM orders o
JOIN order_revenue or_rev USING (order_id)
GROUP BY month, channel
ORDER BY month, channel
