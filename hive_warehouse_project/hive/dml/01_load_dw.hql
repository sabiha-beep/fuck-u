-- Load from raw external tables into DW tables
SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;

USE dw_db;

-- Refresh dims (full reload for this demo)
INSERT OVERWRITE TABLE dim_customers
SELECT customer_id, full_name, email, city, state, CAST(signup_date AS DATE)
FROM raw_db.raw_customers;

INSERT OVERWRITE TABLE dim_products
SELECT product_id, product_name, category, unit_price
FROM raw_db.raw_products;

-- Facts partitioned by order_month
INSERT OVERWRITE TABLE fact_orders PARTITION (order_month)
SELECT 
  o.order_id,
  o.customer_id,
  CAST(o.order_date AS DATE) AS order_date,
  o.order_status,
  o.total_amount,
  DATE_FORMAT(CAST(o.order_date AS DATE), 'yyyy-MM') AS order_month
FROM raw_db.raw_orders o;

INSERT OVERWRITE TABLE fact_order_items PARTITION (order_month)
SELECT 
  i.order_id,
  i.product_id,
  i.quantity,
  i.unit_price,
  i.discount_rate,
  i.extended_price,
  DATE_FORMAT(CAST(o.order_date AS DATE), 'yyyy-MM') AS order_month
FROM raw_db.raw_order_items i
JOIN raw_db.raw_orders o ON i.order_id = o.order_id;
