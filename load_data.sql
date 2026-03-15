-- ========================================
-- LOAD DATA INTO HIVE TABLES
-- ========================================
-- Execute this script after creating tables
-- Ensure CSV files are in HDFS before running

USE ecommerce_dw;

-- Load Customers data
LOAD DATA LOCAL INPATH '/path/to/data_customers.csv' 
OVERWRITE INTO TABLE customers;

-- Load Products data
LOAD DATA LOCAL INPATH '/path/to/data_products.csv' 
OVERWRITE INTO TABLE products;

-- Load Orders data
LOAD DATA LOCAL INPATH '/path/to/data_orders.csv' 
OVERWRITE INTO TABLE orders;

-- Verify data loaded successfully
SELECT 'Customers count:' as table_name, COUNT(*) as record_count FROM customers
UNION ALL
SELECT 'Products count:', COUNT(*) FROM products
UNION ALL
SELECT 'Orders count:', COUNT(*) FROM orders;
