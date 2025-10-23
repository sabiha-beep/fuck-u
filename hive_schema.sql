-- ========================================
-- HIVE DATA WAREHOUSE - E-COMMERCE SYSTEM
-- ========================================
-- This script creates the data warehouse schema
-- Date: 2025-10-23

-- Create database
CREATE DATABASE IF NOT EXISTS ecommerce_dw;
USE ecommerce_dw;

-- ========================================
-- TABLE 1: CUSTOMERS
-- ========================================
-- Stores customer information
CREATE TABLE IF NOT EXISTS customers (
    customer_id INT,
    customer_name STRING,
    email STRING,
    country STRING,
    city STRING,
    registration_date DATE,
    customer_segment STRING,
    loyalty_points INT
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE;

-- ========================================
-- TABLE 2: PRODUCTS
-- ========================================
-- Stores product catalog information
CREATE TABLE IF NOT EXISTS products (
    product_id INT,
    product_name STRING,
    category STRING,
    subcategory STRING,
    unit_price DECIMAL(10,2),
    supplier STRING,
    stock_quantity INT,
    launch_date DATE
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE;

-- ========================================
-- TABLE 3: ORDERS
-- ========================================
-- Stores order transaction information
CREATE TABLE IF NOT EXISTS orders (
    order_id INT,
    customer_id INT,
    product_id INT,
    order_date DATE,
    quantity INT,
    discount_percent DECIMAL(5,2),
    shipping_cost DECIMAL(10,2),
    payment_method STRING,
    order_status STRING
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE;
