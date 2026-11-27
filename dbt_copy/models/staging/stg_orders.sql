-- models/staging/stg_orders.sql
SELECT
  order_id,
  order_date,
  order_type AS channel,
  'Guest' AS customer_type
FROM {{ source('raw', 'orders') }}