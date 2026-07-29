-- Create database and external tables for retail_dw
CREATE DATABASE IF NOT EXISTS retail_dw;
USE retail_dw;

-- Customers dimension
CREATE EXTERNAL TABLE IF NOT EXISTS customers (
  customer_id INT,
  first_name STRING,
  last_name STRING,
  email STRING,
  phone STRING,
  city STRING,
  state STRING,
  country STRING,
  signup_date DATE
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES (
  "separatorChar" = ",",
  "quoteChar" = "\"",
  "escapeChar" = "\\"
)
STORED AS TEXTFILE
LOCATION '${hivevar:data_dir}/customers';

-- Products dimension
CREATE EXTERNAL TABLE IF NOT EXISTS products (
  product_id INT,
  product_name STRING,
  category STRING,
  brand STRING,
  price DECIMAL(10,2),
  active BOOLEAN
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES (
  "separatorChar" = ",",
  "quoteChar" = "\"",
  "escapeChar" = "\\"
)
STORED AS TEXTFILE
LOCATION '${hivevar:data_dir}/products';

-- Orders fact (header)
CREATE EXTERNAL TABLE IF NOT EXISTS orders (
  order_id INT,
  customer_id INT,
  order_date DATE,
  status STRING,
  payment_method STRING,
  total_amount DECIMAL(12,2),
  shipping_city STRING,
  shipping_state STRING,
  shipping_country STRING
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES (
  "separatorChar" = ",",
  "quoteChar" = "\"",
  "escapeChar" = "\\"
)
STORED AS TEXTFILE
LOCATION '${hivevar:data_dir}/orders';

-- Order items fact (line items)
CREATE EXTERNAL TABLE IF NOT EXISTS order_items (
  order_item_id INT,
  order_id INT,
  product_id INT,
  quantity INT,
  unit_price DECIMAL(10,2),
  discount DECIMAL(10,2),
  line_total DECIMAL(12,2)
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES (
  "separatorChar" = ",",
  "quoteChar" = "\"",
  "escapeChar" = "\\"
)
STORED AS TEXTFILE
LOCATION '${hivevar:data_dir}/order_items';

-- Optional views for convenience
CREATE OR REPLACE VIEW v_order_enriched AS
SELECT o.order_id,
       o.order_date,
       o.status,
       o.payment_method,
       o.total_amount,
       c.customer_id,
       concat_ws(' ', c.first_name, c.last_name) AS customer_name,
       c.city AS customer_city,
       c.country AS customer_country
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id;
