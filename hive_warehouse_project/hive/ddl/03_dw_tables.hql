-- Managed dimensional model in dw_db
USE dw_db;

-- Dimension: customers (SCD Type 1 simple)
CREATE TABLE IF NOT EXISTS dim_customers (
  customer_id INT,
  full_name STRING,
  email STRING,
  city STRING,
  state STRING,
  signup_date DATE
)
CLUSTERED BY (state) INTO 8 BUCKETS
STORED AS ORC
TBLPROPERTIES ('transactional'='false');

-- Dimension: products
CREATE TABLE IF NOT EXISTS dim_products (
  product_id INT,
  product_name STRING,
  category STRING,
  unit_price DECIMAL(10,2)
)
CLUSTERED BY (category) INTO 8 BUCKETS
STORED AS ORC
TBLPROPERTIES ('transactional'='false');

-- Fact: orders
CREATE TABLE IF NOT EXISTS fact_orders (
  order_id INT,
  customer_id INT,
  order_date DATE,
  order_status STRING,
  total_amount DECIMAL(12,2)
)
PARTITIONED BY (order_month STRING) -- e.g., '2024-01'
STORED AS ORC;

-- Fact: order_items
CREATE TABLE IF NOT EXISTS fact_order_items (
  order_id INT,
  product_id INT,
  quantity INT,
  unit_price DECIMAL(10,2),
  discount_rate DECIMAL(4,2),
  extended_price DECIMAL(12,2)
)
PARTITIONED BY (order_month STRING)
STORED AS ORC;
