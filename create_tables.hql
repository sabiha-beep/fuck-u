-- Hive Data Warehouse DDL Script
-- E-commerce Retail System

-- Create database
CREATE DATABASE IF NOT EXISTS retail_warehouse;
USE retail_warehouse;

-- Drop tables if they exist (for clean recreation)
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

-- Create customers table
CREATE TABLE customers (
    customer_id BIGINT,
    first_name STRING,
    last_name STRING,
    email STRING,
    phone STRING,
    city STRING,
    state STRING,
    country STRING,
    registration_date DATE,
    customer_tier STRING,
    total_spent DECIMAL(10,2)
)
COMMENT 'Customer information and demographics'
STORED AS TEXTFILE
TBLPROPERTIES ('skip.header.line.count'='1');

-- Create products table
CREATE TABLE products (
    product_id BIGINT,
    product_name STRING,
    category STRING,
    subcategory STRING,
    brand STRING,
    price DECIMAL(10,2),
    cost DECIMAL(10,2),
    stock_quantity INT,
    is_active BOOLEAN,
    created_date DATE
)
COMMENT 'Product catalog information'
STORED AS TEXTFILE
TBLPROPERTIES ('skip.header.line.count'='1');

-- Create orders table
CREATE TABLE orders (
    order_id BIGINT,
    customer_id BIGINT,
    product_id BIGINT,
    order_date DATE,
    quantity INT,
    unit_price DECIMAL(10,2),
    total_amount DECIMAL(10,2),
    discount_percent DECIMAL(5,2),
    shipping_cost DECIMAL(10,2),
    order_status STRING,
    payment_method STRING
)
COMMENT 'Order transactions and details'
STORED AS TEXTFILE
TBLPROPERTIES ('skip.header.line.count'='1');

-- Show tables
SHOW TABLES;