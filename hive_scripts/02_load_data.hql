-- ========================================
-- E-Commerce Data Warehouse - Data Loading
-- ========================================

USE ecommerce_dw;

-- ========================================
-- LOAD DATA INTO TABLES
-- ========================================

-- Load customers data
LOAD DATA LOCAL INPATH '/workspace/data/customers.csv' 
OVERWRITE INTO TABLE customers;

-- Load products data
LOAD DATA LOCAL INPATH '/workspace/data/products.csv' 
OVERWRITE INTO TABLE products;

-- Load orders data
LOAD DATA LOCAL INPATH '/workspace/data/orders.csv' 
OVERWRITE INTO TABLE orders;

-- ========================================
-- VERIFY DATA LOADING
-- ========================================

-- Check record counts
SELECT 'customers' as table_name, COUNT(*) as record_count FROM customers
UNION ALL
SELECT 'products' as table_name, COUNT(*) as record_count FROM products
UNION ALL
SELECT 'orders' as table_name, COUNT(*) as record_count FROM orders;

-- Sample data verification
SELECT 'CUSTOMERS SAMPLE:' as info;
SELECT * FROM customers LIMIT 5;

SELECT 'PRODUCTS SAMPLE:' as info;
SELECT * FROM products LIMIT 5;

SELECT 'ORDERS SAMPLE:' as info;
SELECT * FROM orders LIMIT 5;

-- Data quality checks
SELECT 'DATA QUALITY CHECKS:' as info;

-- Check for null customer IDs in orders
SELECT COUNT(*) as null_customer_ids 
FROM orders 
WHERE customer_id IS NULL;

-- Check for null product IDs in orders
SELECT COUNT(*) as null_product_ids 
FROM orders 
WHERE product_id IS NULL;

-- Verify referential integrity
SELECT COUNT(*) as orphaned_orders_customers
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

SELECT COUNT(*) as orphaned_orders_products
FROM orders o
LEFT JOIN products p ON o.product_id = p.product_id
WHERE p.product_id IS NULL;