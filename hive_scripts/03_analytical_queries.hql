-- ========================================
-- E-Commerce Data Warehouse - Analytical Queries
-- ========================================

USE ecommerce_dw;

-- ========================================
-- QUERY 1: Customer Lifetime Value Analysis
-- Complex aggregation with customer segmentation
-- ========================================
SELECT 
    'QUERY 1: Customer Lifetime Value Analysis' as query_info;

SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) as customer_name,
    c.city,
    c.state,
    c.age,
    c.gender,
    COUNT(DISTINCT o.order_id) as total_orders,
    SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100) + o.shipping_cost) as total_revenue,
    AVG(o.quantity * o.unit_price * (1 - o.discount_percent/100) + o.shipping_cost) as avg_order_value,
    DATEDIFF(MAX(o.order_date), MIN(o.order_date)) as customer_lifespan_days,
    CASE 
        WHEN SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100) + o.shipping_cost) > 2000 THEN 'High Value'
        WHEN SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100) + o.shipping_cost) > 1000 THEN 'Medium Value'
        ELSE 'Low Value'
    END as customer_segment
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.customer_id, c.first_name, c.last_name, c.city, c.state, c.age, c.gender
HAVING COUNT(DISTINCT o.order_id) >= 2
ORDER BY total_revenue DESC
LIMIT 15;

-- ========================================
-- QUERY 2: Product Performance Dashboard
-- Multi-dimensional analysis with profitability metrics
-- ========================================
SELECT 
    'QUERY 2: Product Performance Dashboard' as query_info;

SELECT 
    p.category,
    p.subcategory,
    p.brand,
    COUNT(DISTINCT p.product_id) as products_in_category,
    COUNT(DISTINCT o.order_id) as total_orders,
    SUM(o.quantity) as total_units_sold,
    ROUND(SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100)), 2) as gross_revenue,
    ROUND(SUM(o.quantity * p.cost), 2) as total_cost,
    ROUND(SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100)) - SUM(o.quantity * p.cost), 2) as gross_profit,
    ROUND((SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100)) - SUM(o.quantity * p.cost)) / 
          SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100)) * 100, 2) as profit_margin_percent,
    ROUND(AVG(o.discount_percent), 2) as avg_discount_percent
FROM products p
JOIN orders o ON p.product_id = o.product_id
WHERE o.order_status IN ('Delivered', 'Shipped')
GROUP BY p.category, p.subcategory, p.brand
HAVING SUM(o.quantity) > 2
ORDER BY gross_profit DESC;

-- ========================================
-- QUERY 3: Time Series Sales Analysis
-- Temporal analysis with growth metrics
-- ========================================
SELECT 
    'QUERY 3: Time Series Sales Analysis' as query_info;

WITH monthly_sales AS (
    SELECT 
        YEAR(o.order_date) as year,
        MONTH(o.order_date) as month,
        COUNT(DISTINCT o.order_id) as orders_count,
        SUM(o.quantity) as units_sold,
        ROUND(SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100)), 2) as monthly_revenue,
        COUNT(DISTINCT o.customer_id) as unique_customers
    FROM orders o
    WHERE o.order_status = 'Delivered'
    GROUP BY YEAR(o.order_date), MONTH(o.order_date)
)
SELECT 
    year,
    month,
    orders_count,
    units_sold,
    monthly_revenue,
    unique_customers,
    ROUND(monthly_revenue / orders_count, 2) as avg_order_value,
    LAG(monthly_revenue) OVER (ORDER BY year, month) as prev_month_revenue,
    ROUND(((monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY year, month)) / 
           LAG(monthly_revenue) OVER (ORDER BY year, month)) * 100, 2) as revenue_growth_percent
FROM monthly_sales
ORDER BY year, month;

-- ========================================
-- QUERY 4: Geographic Sales Distribution
-- Regional analysis with ranking
-- ========================================
SELECT 
    'QUERY 4: Geographic Sales Distribution' as query_info;

SELECT 
    c.state,
    c.country,
    COUNT(DISTINCT c.customer_id) as total_customers,
    COUNT(DISTINCT o.order_id) as total_orders,
    SUM(o.quantity) as total_units_sold,
    ROUND(SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100)), 2) as total_revenue,
    ROUND(AVG(c.age), 1) as avg_customer_age,
    ROUND(SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100)) / COUNT(DISTINCT c.customer_id), 2) as revenue_per_customer,
    RANK() OVER (ORDER BY SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100)) DESC) as revenue_rank,
    ROUND(SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100)) / 
          (SELECT SUM(quantity * unit_price * (1 - discount_percent/100)) FROM orders WHERE order_status = 'Delivered') * 100, 2) as revenue_percentage
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.state, c.country
HAVING COUNT(DISTINCT o.order_id) >= 3
ORDER BY total_revenue DESC;

-- ========================================
-- QUERY 5: Customer Behavior Analysis
-- Advanced segmentation with payment preferences
-- ========================================
SELECT 
    'QUERY 5: Customer Behavior Analysis' as query_info;

SELECT 
    c.age_group,
    c.gender,
    o.payment_method,
    COUNT(DISTINCT c.customer_id) as customers_count,
    COUNT(DISTINCT o.order_id) as orders_count,
    ROUND(AVG(o.quantity * o.unit_price * (1 - o.discount_percent/100)), 2) as avg_order_value,
    ROUND(AVG(o.discount_percent), 2) as avg_discount_used,
    ROUND(SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100)), 2) as total_revenue,
    ROUND(AVG(DATEDIFF(o.order_date, c.registration_date)), 0) as avg_days_to_first_purchase
FROM (
    SELECT *,
        CASE 
            WHEN age < 25 THEN '18-24'
            WHEN age < 35 THEN '25-34'
            WHEN age < 45 THEN '35-44'
            ELSE '45+'
        END as age_group
    FROM customers
) c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status IN ('Delivered', 'Shipped')
GROUP BY c.age_group, c.gender, o.payment_method
HAVING COUNT(DISTINCT o.order_id) >= 2
ORDER BY c.age_group, c.gender, total_revenue DESC;

-- ========================================
-- QUERY 6: Inventory and Supplier Analysis
-- Supply chain analytics with performance metrics
-- ========================================
SELECT 
    'QUERY 6: Inventory and Supplier Analysis' as query_info;

SELECT 
    p.supplier_id,
    p.category,
    COUNT(DISTINCT p.product_id) as products_supplied,
    SUM(o.quantity) as total_units_sold,
    ROUND(SUM(o.quantity * p.price), 2) as total_retail_value,
    ROUND(SUM(o.quantity * p.cost), 2) as total_cost_value,
    ROUND(AVG(p.price - p.cost), 2) as avg_profit_per_unit,
    ROUND((SUM(o.quantity * p.price) - SUM(o.quantity * p.cost)) / SUM(o.quantity * p.price) * 100, 2) as profit_margin_percent,
    COUNT(DISTINCT o.customer_id) as customers_reached,
    ROUND(SUM(o.quantity * p.price) / COUNT(DISTINCT p.product_id), 2) as revenue_per_product,
    CASE 
        WHEN SUM(o.quantity) > 10 THEN 'High Volume'
        WHEN SUM(o.quantity) > 5 THEN 'Medium Volume'
        ELSE 'Low Volume'
    END as supplier_performance
FROM products p
JOIN orders o ON p.product_id = o.product_id
WHERE o.order_status = 'Delivered' AND p.status = 'Active'
GROUP BY p.supplier_id, p.category
HAVING COUNT(DISTINCT p.product_id) >= 1
ORDER BY total_retail_value DESC;

-- ========================================
-- QUERY 7: Order Status and Fulfillment Analysis
-- Operational metrics with conversion rates
-- ========================================
SELECT 
    'QUERY 7: Order Status and Fulfillment Analysis' as query_info;

WITH order_metrics AS (
    SELECT 
        o.order_status,
        o.payment_method,
        COUNT(*) as order_count,
        ROUND(AVG(o.quantity * o.unit_price * (1 - o.discount_percent/100) + o.shipping_cost), 2) as avg_order_value,
        ROUND(AVG(o.shipping_cost), 2) as avg_shipping_cost,
        ROUND(AVG(o.discount_percent), 2) as avg_discount_percent,
        MIN(o.order_date) as first_order_date,
        MAX(o.order_date) as last_order_date
    FROM orders o
    GROUP BY o.order_status, o.payment_method
)
SELECT 
    order_status,
    payment_method,
    order_count,
    avg_order_value,
    avg_shipping_cost,
    avg_discount_percent,
    ROUND(order_count * 100.0 / SUM(order_count) OVER(), 2) as status_percentage,
    ROUND(order_count * 100.0 / SUM(order_count) OVER(PARTITION BY payment_method), 2) as payment_method_percentage,
    DATEDIFF(last_order_date, first_order_date) as date_range_days
FROM order_metrics
ORDER BY order_status, order_count DESC;

-- ========================================
-- QUERY 8: Advanced Product Recommendation Analysis
-- Cross-selling and market basket analysis
-- ========================================
SELECT 
    'QUERY 8: Advanced Product Recommendation Analysis' as query_info;

WITH customer_product_pairs AS (
    SELECT DISTINCT
        o1.customer_id,
        o1.product_id as product_a,
        o2.product_id as product_b,
        p1.product_name as product_a_name,
        p2.product_name as product_b_name,
        p1.category as category_a,
        p2.category as category_b
    FROM orders o1
    JOIN orders o2 ON o1.customer_id = o2.customer_id AND o1.product_id < o2.product_id
    JOIN products p1 ON o1.product_id = p1.product_id
    JOIN products p2 ON o2.product_id = p2.product_id
    WHERE o1.order_status = 'Delivered' AND o2.order_status = 'Delivered'
),
product_combinations AS (
    SELECT 
        product_a,
        product_b,
        product_a_name,
        product_b_name,
        category_a,
        category_b,
        COUNT(*) as co_purchase_count,
        COUNT(DISTINCT customer_id) as unique_customers
    FROM customer_product_pairs
    GROUP BY product_a, product_b, product_a_name, product_b_name, category_a, category_b
    HAVING COUNT(*) >= 2
)
SELECT 
    product_a_name,
    product_b_name,
    CASE 
        WHEN category_a = category_b THEN 'Same Category'
        ELSE 'Cross Category'
    END as relationship_type,
    co_purchase_count,
    unique_customers,
    ROUND(co_purchase_count * 100.0 / (SELECT COUNT(DISTINCT customer_id) FROM orders), 2) as market_penetration_percent,
    RANK() OVER (ORDER BY co_purchase_count DESC) as popularity_rank
FROM product_combinations
ORDER BY co_purchase_count DESC, unique_customers DESC
LIMIT 20;