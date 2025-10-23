-- ========================================
-- HIVE DATA WAREHOUSE - 8 ANALYTICAL QUERIES
-- ========================================
-- E-Commerce Data Warehouse Queries
-- Date: 2025-10-23

USE ecommerce_dw;

-- ========================================
-- QUERY 1: Total Revenue by Product Category
-- ========================================
-- Calculates total revenue (after discount) for each product category
-- Complexity: JOIN, Aggregation, Arithmetic operations

SELECT 
    p.category,
    COUNT(DISTINCT o.order_id) as total_orders,
    SUM(o.quantity) as total_units_sold,
    ROUND(SUM(o.quantity * p.unit_price * (1 - o.discount_percent/100)), 2) as total_revenue
FROM orders o
JOIN products p ON o.product_id = p.product_id
WHERE o.order_status != 'Cancelled'
GROUP BY p.category
ORDER BY total_revenue DESC;


-- ========================================
-- QUERY 2: Top 5 Customers by Total Spending
-- ========================================
-- Identifies most valuable customers based on total purchase amount
-- Complexity: Multi-table JOIN, Aggregation, TOP-N, Complex calculation

SELECT 
    c.customer_id,
    c.customer_name,
    c.country,
    c.customer_segment,
    COUNT(o.order_id) as total_orders,
    ROUND(SUM(o.quantity * p.unit_price * (1 - o.discount_percent/100) + o.shipping_cost), 2) as total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN products p ON o.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY c.customer_id, c.customer_name, c.country, c.customer_segment
ORDER BY total_spent DESC
LIMIT 5;


-- ========================================
-- QUERY 3: Product Performance Analysis
-- ========================================
-- Analyzes product sales performance with average discount
-- Complexity: JOIN, Multiple aggregations, Filtering

SELECT 
    p.product_id,
    p.product_name,
    p.category,
    p.unit_price,
    COUNT(o.order_id) as times_ordered,
    SUM(o.quantity) as total_quantity_sold,
    ROUND(AVG(o.discount_percent), 2) as avg_discount_percent,
    ROUND(SUM(o.quantity * p.unit_price * (1 - o.discount_percent/100)), 2) as net_revenue
FROM products p
LEFT JOIN orders o ON p.product_id = o.product_id AND o.order_status != 'Cancelled'
GROUP BY p.product_id, p.product_name, p.category, p.unit_price
HAVING COUNT(o.order_id) > 0
ORDER BY net_revenue DESC;


-- ========================================
-- QUERY 4: Monthly Order Trends
-- ========================================
-- Shows order trends by month with revenue metrics
-- Complexity: Date functions, Aggregation, Window functions concept

SELECT 
    YEAR(o.order_date) as order_year,
    MONTH(o.order_date) as order_month,
    COUNT(DISTINCT o.order_id) as total_orders,
    COUNT(DISTINCT o.customer_id) as unique_customers,
    ROUND(AVG(o.quantity * p.unit_price), 2) as avg_order_value,
    ROUND(SUM(o.quantity * p.unit_price * (1 - o.discount_percent/100)), 2) as monthly_revenue
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY YEAR(o.order_date), MONTH(o.order_date)
ORDER BY order_year, order_month;


-- ========================================
-- QUERY 5: Customer Segmentation Analysis
-- ========================================
-- Analyzes customer behavior by segment with loyalty metrics
-- Complexity: JOIN, GROUP BY, Multiple aggregations, Conditional logic

SELECT 
    c.customer_segment,
    COUNT(DISTINCT c.customer_id) as customer_count,
    ROUND(AVG(c.loyalty_points), 2) as avg_loyalty_points,
    COUNT(o.order_id) as total_orders,
    ROUND(AVG(o.quantity), 2) as avg_items_per_order,
    ROUND(SUM(o.quantity * p.unit_price * (1 - o.discount_percent/100)) / COUNT(DISTINCT c.customer_id), 2) as avg_revenue_per_customer
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
LEFT JOIN products p ON o.product_id = p.product_id
GROUP BY c.customer_segment
ORDER BY avg_revenue_per_customer DESC;


-- ========================================
-- QUERY 6: Payment Method Preferences by Country
-- ========================================
-- Analyzes payment method usage across different countries
-- Complexity: Multi-table JOIN, GROUP BY multiple columns, Counting

SELECT 
    c.country,
    o.payment_method,
    COUNT(o.order_id) as order_count,
    ROUND(SUM(o.quantity * p.unit_price * (1 - o.discount_percent/100)), 2) as total_amount,
    ROUND(AVG(o.shipping_cost), 2) as avg_shipping_cost
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN products p ON o.product_id = p.product_id
WHERE o.order_status IN ('Delivered', 'Shipped')
GROUP BY c.country, o.payment_method
ORDER BY c.country, order_count DESC;


-- ========================================
-- QUERY 7: Order Status Distribution
-- ========================================
-- Shows distribution of orders by status with financial impact
-- Complexity: Aggregation, Conditional aggregation, CASE statements

SELECT 
    o.order_status,
    COUNT(o.order_id) as order_count,
    ROUND(100.0 * COUNT(o.order_id) / (SELECT COUNT(*) FROM orders), 2) as percentage,
    ROUND(SUM(o.quantity * p.unit_price), 2) as gross_value,
    ROUND(SUM(o.quantity * p.unit_price * o.discount_percent/100), 2) as total_discount_given,
    ROUND(SUM(o.shipping_cost), 2) as total_shipping_revenue
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY o.order_status
ORDER BY order_count DESC;


-- ========================================
-- QUERY 8: High-Value Products with Low Stock Alert
-- ========================================
-- Identifies valuable products that need restocking
-- Complexity: Subquery, JOIN, Filtering, Complex conditions

SELECT 
    p.product_id,
    p.product_name,
    p.category,
    p.stock_quantity,
    p.unit_price,
    COUNT(o.order_id) as order_frequency,
    SUM(o.quantity) as total_sold,
    ROUND(SUM(o.quantity * p.unit_price * (1 - o.discount_percent/100)), 2) as revenue_generated,
    CASE 
        WHEN p.stock_quantity < 50 THEN 'URGENT'
        WHEN p.stock_quantity < 100 THEN 'MODERATE'
        ELSE 'SUFFICIENT'
    END as stock_alert
FROM products p
JOIN orders o ON p.product_id = o.product_id
WHERE o.order_status != 'Cancelled'
GROUP BY p.product_id, p.product_name, p.category, p.stock_quantity, p.unit_price
HAVING SUM(o.quantity) >= 2
ORDER BY revenue_generated DESC, p.stock_quantity ASC;
