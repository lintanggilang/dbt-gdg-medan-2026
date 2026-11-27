-- models/staging/stg_order_items.sql
SELECT
  order_id,
  product_id,
  quantity,
  price
FROM {{ source('raw', 'order_items') }}