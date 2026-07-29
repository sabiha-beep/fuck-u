-- 1) Monthly revenue and order counts
USE dw_db;

-- Query 1: Monthly revenue and orders
SELECT order_month,
       COUNT(DISTINCT order_id) AS num_orders,
       ROUND(SUM(total_amount), 2) AS revenue
FROM fact_orders
GROUP BY order_month
ORDER BY order_month;

-- Query 2: Top 5 products by revenue
SELECT p.product_id, p.product_name, p.category,
       ROUND(SUM(i.extended_price), 2) AS product_revenue
FROM fact_order_items i
JOIN dim_products p ON i.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.category
ORDER BY product_revenue DESC
LIMIT 5;

-- Query 3: Customer LTV (total spend) and first order month
WITH customer_orders AS (
  SELECT o.customer_id,
         MIN(order_month) AS first_month,
         SUM(total_amount) AS ltv
  FROM fact_orders o
  GROUP BY o.customer_id
)
SELECT c.customer_id, c.full_name, c.state, first_month, ROUND(ltv, 2) AS ltv
FROM customer_orders co
JOIN dim_customers c ON co.customer_id = c.customer_id
ORDER BY ltv DESC
LIMIT 10;

-- Query 4: Category share of wallet per month
SELECT i.order_month,
       p.category,
       ROUND(SUM(i.extended_price), 2) AS category_revenue,
       ROUND(100 * SUM(i.extended_price) / SUM(SUM(i.extended_price)) OVER (PARTITION BY i.order_month), 2) AS share_pct
FROM fact_order_items i
JOIN dim_products p ON i.product_id = p.product_id
GROUP BY i.order_month, p.category
ORDER BY i.order_month, share_pct DESC;

-- Query 5: Discount effectiveness (avg discount vs revenue)
SELECT p.category,
       ROUND(AVG(i.discount_rate), 3) AS avg_discount,
       ROUND(SUM(i.extended_price), 2) AS revenue
FROM fact_order_items i
JOIN dim_products p ON i.product_id = p.product_id
GROUP BY p.category
ORDER BY avg_discount DESC;

-- Query 6: Repeat customers (>= 2 orders)
WITH counts AS (
  SELECT customer_id, COUNT(DISTINCT order_id) AS order_count
  FROM fact_orders
  GROUP BY customer_id
)
SELECT c.customer_id, c.full_name, c.state, order_count
FROM counts
JOIN dim_customers c ON counts.customer_id = c.customer_id
WHERE order_count >= 2
ORDER BY order_count DESC, c.customer_id;

-- Query 7: City-level revenue by month
SELECT cu.state, cu.city, o.order_month,
       ROUND(SUM(o.total_amount), 2) AS revenue
FROM fact_orders o
JOIN dim_customers cu ON o.customer_id = cu.customer_id
GROUP BY cu.state, cu.city, o.order_month
ORDER BY revenue DESC
LIMIT 20;

-- Query 8: On-time fulfillment rate (assume DELIVERED are on-time for demo)
SELECT order_month,
       ROUND(100.0 * SUM(CASE WHEN order_status = 'DELIVERED' THEN 1 ELSE 0 END) / COUNT(1), 2) AS delivered_rate_pct
FROM fact_orders
GROUP BY order_month
ORDER BY order_month;
