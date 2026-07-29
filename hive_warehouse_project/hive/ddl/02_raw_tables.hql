-- External raw tables mapping to CSV files (no headers)
USE raw_db;

-- Adjust LOCATIONs to your HDFS paths (ingest script will place files)
CREATE EXTERNAL TABLE IF NOT EXISTS raw_customers (
  customer_id INT,
  full_name STRING,
  email STRING,
  city STRING,
  state STRING,
  signup_date STRING
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe'
WITH SERDEPROPERTIES (
  'field.delim' = ',',
  'serialization.format' = ','
)
STORED AS TEXTFILE
LOCATION '/data/raw/customers';

CREATE EXTERNAL TABLE IF NOT EXISTS raw_products (
  product_id INT,
  product_name STRING,
  category STRING,
  unit_price DECIMAL(10,2)
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe'
WITH SERDEPROPERTIES (
  'field.delim' = ',',
  'serialization.format' = ','
)
STORED AS TEXTFILE
LOCATION '/data/raw/products';

CREATE EXTERNAL TABLE IF NOT EXISTS raw_orders (
  order_id INT,
  customer_id INT,
  order_date STRING,
  order_status STRING,
  total_amount DECIMAL(12,2)
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe'
WITH SERDEPROPERTIES (
  'field.delim' = ',',
  'serialization.format' = ','
)
STORED AS TEXTFILE
LOCATION '/data/raw/orders';

CREATE EXTERNAL TABLE IF NOT EXISTS raw_order_items (
  order_id INT,
  product_id INT,
  quantity INT,
  unit_price DECIMAL(10,2),
  discount_rate DECIMAL(4,2),
  extended_price DECIMAL(12,2)
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe'
WITH SERDEPROPERTIES (
  'field.delim' = ',',
  'serialization.format' = ','
)
STORED AS TEXTFILE
LOCATION '/data/raw/order_items';
