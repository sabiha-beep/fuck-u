-- Hive Data Warehouse Queries
-- 8 Complex Queries for E-commerce Retail Analysis

USE retail_warehouse;

-- Query 1: Customer Tier Analysis - Total Sales by Customer Tier
-- Shows sales distribution across different customer segments
SELECT 
    c.customer_tier,
    COUNT(DISTINCT c.customer_id) as customer_count,
    COUNT(o.order_id) as total_orders,
    ROUND(SUM(o.total_amount), 2) as total_sales,
    ROUND(AVG(o.total_amount), 2) as avg_order_value,
    ROUND(SUM(o.total_amount) / COUNT(DISTINCT c.customer_id), 2) as sales_per_customer
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_tier
ORDER BY total_sales DESC;

-- Query 2: Product Performance Analysis - Top Selling Products by Category
-- Complex join with aggregations to show product performance
SELECT 
    p.category,
    p.subcategory,
    p.brand,
    p.product_name,
    COUNT(o.order_id) as order_count,
    SUM(o.quantity) as total_quantity_sold,
    ROUND(SUM(o.total_amount), 2) as total_revenue,
    ROUND(AVG(o.unit_price), 2) as avg_selling_price,
    ROUND(SUM(o.total_amount) - SUM(o.quantity * p.cost), 2) as total_profit
FROM products p
INNER JOIN orders o ON p.product_id = o.product_id
WHERE o.order_status != 'Cancelled'
GROUP BY p.category, p.subcategory, p.brand, p.product_name
HAVING COUNT(o.order_id) >= 2
ORDER BY total_revenue DESC
LIMIT 15;

-- Query 3: Monthly Sales Trend Analysis
-- Time-based analysis with window functions
SELECT 
    YEAR(o.order_date) as year,
    MONTH(o.order_date) as month,
    COUNT(o.order_id) as order_count,
    ROUND(SUM(o.total_amount), 2) as monthly_revenue,
    ROUND(AVG(o.total_amount), 2) as avg_order_value,
    ROUND(SUM(o.total_amount) - SUM(o.quantity * p.cost), 2) as monthly_profit,
    ROUND((SUM(o.total_amount) - LAG(SUM(o.total_amount)) OVER (ORDER BY YEAR(o.order_date), MONTH(o.order_date))) / 
          LAG(SUM(o.total_amount)) OVER (ORDER BY YEAR(o.order_date), MONTH(o.order_date)) * 100, 2) as revenue_growth_pct
FROM orders o
INNER JOIN products p ON o.product_id = p.product_id
WHERE o.order_status != 'Cancelled'
GROUP BY YEAR(o.order_date), MONTH(o.order_date)
ORDER BY year, month;

-- Query 4: Geographic Sales Analysis - Sales by State and City
-- Geographic analysis with customer and order data
SELECT 
    c.state,
    c.city,
    COUNT(DISTINCT c.customer_id) as customer_count,
    COUNT(o.order_id) as order_count,
    ROUND(SUM(o.total_amount), 2) as total_sales,
    ROUND(AVG(o.total_amount), 2) as avg_order_value,
    ROUND(SUM(o.total_amount) / COUNT(DISTINCT c.customer_id), 2) as sales_per_customer
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status != 'Cancelled'
GROUP BY c.state, c.city
HAVING COUNT(o.order_id) >= 2
ORDER BY total_sales DESC
LIMIT 20;

-- Query 5: Customer Lifetime Value Analysis
-- Advanced analytics for customer segmentation
SELECT 
    c.customer_tier,
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) as customer_name,
    c.city,
    c.state,
    COUNT(o.order_id) as total_orders,
    ROUND(SUM(o.total_amount), 2) as lifetime_value,
    ROUND(AVG(o.total_amount), 2) as avg_order_value,
    ROUND(MAX(o.order_date) - MIN(o.order_date), 0) as customer_lifespan_days,
    ROUND(SUM(o.total_amount) / (DATEDIFF(MAX(o.order_date), MIN(o.order_date)) + 1), 2) as daily_value,
    CASE 
        WHEN SUM(o.total_amount) >= 5000 THEN 'High Value'
        WHEN SUM(o.total_amount) >= 1000 THEN 'Medium Value'
        ELSE 'Low Value'
    END as value_segment
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status != 'Cancelled'
GROUP BY c.customer_tier, c.customer_id, c.first_name, c.last_name, c.city, c.state
ORDER BY lifetime_value DESC
LIMIT 20;

-- Query 6: Product Category Profitability Analysis
-- Financial analysis with profit margins
SELECT 
    p.category,
    COUNT(DISTINCT p.product_id) as product_count,
    COUNT(o.order_id) as order_count,
    SUM(o.quantity) as total_quantity_sold,
    ROUND(SUM(o.total_amount), 2) as total_revenue,
    ROUND(SUM(o.quantity * p.cost), 2) as total_cost,
    ROUND(SUM(o.total_amount) - SUM(o.quantity * p.cost), 2) as total_profit,
    ROUND((SUM(o.total_amount) - SUM(o.quantity * p.cost)) / SUM(o.total_amount) * 100, 2) as profit_margin_pct,
    ROUND(AVG(p.price), 2) as avg_product_price,
    ROUND(AVG(p.cost), 2) as avg_product_cost
FROM products p
INNER JOIN orders o ON p.product_id = o.product_id
WHERE o.order_status != 'Cancelled'
GROUP BY p.category
ORDER BY total_profit DESC;

-- Query 7: Payment Method and Order Status Analysis
-- Business process analysis
SELECT 
    o.payment_method,
    o.order_status,
    COUNT(o.order_id) as order_count,
    ROUND(SUM(o.total_amount), 2) as total_amount,
    ROUND(AVG(o.total_amount), 2) as avg_order_value,
    ROUND(COUNT(o.order_id) * 100.0 / SUM(COUNT(o.order_id)) OVER (PARTITION BY o.payment_method), 2) as status_percentage
FROM orders o
GROUP BY o.payment_method, o.order_status
ORDER BY o.payment_method, total_amount DESC;

-- Query 8: Advanced Customer Segmentation with RFM Analysis
-- Recency, Frequency, Monetary analysis
WITH customer_metrics AS (
    SELECT 
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) as customer_name,
        c.customer_tier,
        c.city,
        c.state,
        MAX(o.order_date) as last_order_date,
        COUNT(o.order_id) as frequency,
        ROUND(SUM(o.total_amount), 2) as monetary_value,
        ROUND(DATEDIFF(CURRENT_DATE, MAX(o.order_date)), 0) as days_since_last_order
    FROM customers c
    INNER JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status != 'Cancelled'
    GROUP BY c.customer_id, c.first_name, c.last_name, c.customer_tier, c.city, c.state
),
rfm_scores AS (
    SELECT 
        *,
        CASE 
            WHEN days_since_last_order <= 30 THEN 5
            WHEN days_since_last_order <= 60 THEN 4
            WHEN days_since_last_order <= 90 THEN 3
            WHEN days_since_last_order <= 180 THEN 2
            ELSE 1
        END as recency_score,
        CASE 
            WHEN frequency >= 10 THEN 5
            WHEN frequency >= 7 THEN 4
            WHEN frequency >= 4 THEN 3
            WHEN frequency >= 2 THEN 2
            ELSE 1
        END as frequency_score,
        CASE 
            WHEN monetary_value >= 5000 THEN 5
            WHEN monetary_value >= 2000 THEN 4
            WHEN monetary_value >= 1000 THEN 3
            WHEN monetary_value >= 500 THEN 2
            ELSE 1
        END as monetary_score
    FROM customer_metrics
)
SELECT 
    customer_id,
    customer_name,
    customer_tier,
    CONCAT(city, ', ', state) as location,
    last_order_date,
    frequency,
    monetary_value,
    days_since_last_order,
    recency_score,
    frequency_score,
    monetary_score,
    CONCAT(recency_score, frequency_score, monetary_score) as rfm_score,
    CASE 
        WHEN CONCAT(recency_score, frequency_score, monetary_score) IN ('555', '554', '544', '545', '454', '455', '445') THEN 'Champions'
        WHEN CONCAT(recency_score, frequency_score, monetary_score) IN ('543', '444', '435', '355', '354', '345', '344', '335') THEN 'Loyal Customers'
        WHEN CONCAT(recency_score, frequency_score, monetary_score) IN ('512', '511', '422', '421', '412', '411', '311') THEN 'New Customers'
        WHEN CONCAT(recency_score, frequency_score, monetary_score) IN ('155', '154', '144', '214', '215', '115', '114') THEN 'At Risk'
        WHEN CONCAT(recency_score, frequency_score, monetary_score) IN ('111', '112', '121', '131', '141', '151') THEN 'Lost Customers'
        ELSE 'Others'
    END as customer_segment
FROM rfm_scores
ORDER BY monetary_value DESC
LIMIT 25;