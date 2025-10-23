-- ========================================
-- E-Commerce Data Warehouse - Table Creation
-- ========================================

-- Create database for the data warehouse
CREATE DATABASE IF NOT EXISTS ecommerce_dw
COMMENT 'E-commerce data warehouse for analytics'
LOCATION '/user/hive/warehouse/ecommerce_dw.db';

USE ecommerce_dw;

-- ========================================
-- 1. CUSTOMERS DIMENSION TABLE
-- ========================================
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id INT,
    first_name STRING,
    last_name STRING,
    email STRING,
    registration_date DATE,
    city STRING,
    state STRING,
    country STRING,
    age INT,
    gender STRING
)
COMMENT 'Customer dimension table containing customer demographics and registration info'
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE
LOCATION '/user/hive/warehouse/ecommerce_dw.db/customers'
TBLPROPERTIES ('skip.header.line.count'='1');

-- ========================================
-- 2. PRODUCTS DIMENSION TABLE
-- ========================================
DROP TABLE IF EXISTS products;

CREATE TABLE products (
    product_id INT,
    product_name STRING,
    category STRING,
    subcategory STRING,
    brand STRING,
    price DECIMAL(10,2),
    cost DECIMAL(10,2),
    supplier_id INT,
    launch_date DATE,
    status STRING
)
COMMENT 'Product dimension table containing product details, pricing, and supplier info'
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE
LOCATION '/user/hive/warehouse/ecommerce_dw.db/products'
TBLPROPERTIES ('skip.header.line.count'='1');

-- ========================================
-- 3. ORDERS FACT TABLE
-- ========================================
DROP TABLE IF EXISTS orders;

CREATE TABLE orders (
    order_id INT,
    customer_id INT,
    product_id INT,
    order_date DATE,
    quantity INT,
    unit_price DECIMAL(10,2),
    discount_percent DECIMAL(5,2),
    shipping_cost DECIMAL(8,2),
    order_status STRING,
    payment_method STRING
)
COMMENT 'Orders fact table containing transaction details and metrics'
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE
LOCATION '/user/hive/warehouse/ecommerce_dw.db/orders'
TBLPROPERTIES ('skip.header.line.count'='1');

-- ========================================
-- VERIFY TABLE CREATION
-- ========================================
SHOW TABLES;

-- Display table schemas
DESCRIBE FORMATTED customers;
DESCRIBE FORMATTED products;
DESCRIBE FORMATTED orders;