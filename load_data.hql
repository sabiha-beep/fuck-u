-- Data Loading Script for Hive Data Warehouse
-- Load CSV data into Hive tables

USE retail_warehouse;

-- Load customers data
LOAD DATA LOCAL INPATH '/workspace/customers.csv' 
INTO TABLE customers;

-- Load products data
LOAD DATA LOCAL INPATH '/workspace/products.csv' 
INTO TABLE products;

-- Load orders data
LOAD DATA LOCAL INPATH '/workspace/orders.csv' 
INTO TABLE orders;

-- Verify data loaded correctly
SELECT 'Customers' as table_name, COUNT(*) as record_count FROM customers
UNION ALL
SELECT 'Products' as table_name, COUNT(*) as record_count FROM products
UNION ALL
SELECT 'Orders' as table_name, COUNT(*) as record_count FROM orders;

-- Show sample data from each table
SELECT 'CUSTOMERS SAMPLE:' as info;
SELECT * FROM customers LIMIT 5;

SELECT 'PRODUCTS SAMPLE:' as info;
SELECT * FROM products LIMIT 5;

SELECT 'ORDERS SAMPLE:' as info;
SELECT * FROM orders LIMIT 5;