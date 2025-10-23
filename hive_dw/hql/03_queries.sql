USE retail_dw;

-- 1) Total revenue per month
SELECT date_format(order_date, 'yyyy-MM') AS month,
       sum(total_amount) AS monthly_revenue
FROM orders
WHERE status IN ('SHIPPED', 'DELIVERED')
GROUP BY date_format(order_date, 'yyyy-MM')
ORDER BY month;

-- 2) Top 5 customers by spend
SELECT c.customer_id,
       concat_ws(' ', c.first_name, c.last_name) AS customer_name,
       sum(o.total_amount) AS total_spend
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.status IN ('SHIPPED', 'DELIVERED')
GROUP BY c.customer_id, concat_ws(' ', c.first_name, c.last_name)
ORDER BY total_spend DESC
LIMIT 5;

-- 3) Category performance: revenue and average discount rate
WITH line AS (
  SELECT oi.order_id, p.category,
         sum(oi.line_total) AS line_revenue,
         sum(oi.discount) AS line_discount,
         sum(oi.quantity * oi.unit_price) AS gross_value
  FROM order_items oi
  JOIN products p ON oi.product_id = p.product_id
  GROUP BY oi.order_id, p.category
)
SELECT l.category,
       sum(l.line_revenue) AS revenue,
       sum(l.line_discount) AS discounts,
       round(100 * sum(l.line_discount) / sum(l.gross_value), 2) AS avg_discount_pct
FROM line l
JOIN orders o ON l.order_id = o.order_id
WHERE o.status IN ('SHIPPED', 'DELIVERED')
GROUP BY l.category
ORDER BY revenue DESC;

-- 4) Conversion by payment method (share of delivered orders)
SELECT payment_method,
       count(*) AS total_orders,
       sum(case when status = 'DELIVERED' then 1 else 0 end) AS delivered,
       round(100.0 * sum(case when status = 'DELIVERED' then 1 else 0 end)/count(*), 2) AS delivered_rate_pct
FROM orders
GROUP BY payment_method
ORDER BY delivered_rate_pct DESC;

-- 5) RFM-style recency and monetary bucketing per customer
WITH delivered_orders AS (
  SELECT * FROM orders WHERE status = 'DELIVERED'
),
latest AS (
  SELECT customer_id,
         max(order_date) AS last_purchase_date,
         sum(total_amount) AS total_spend
  FROM delivered_orders
  GROUP BY customer_id
)
SELECT l.customer_id,
       datediff(date('2025-01-01'), l.last_purchase_date) AS recency_days,
       l.total_spend,
       case
         when l.total_spend >= 2000 then 'High'
         when l.total_spend >= 800 then 'Medium'
         else 'Low'
       end AS monetary_bucket
FROM latest l
ORDER BY total_spend DESC;

-- 6) Product affinity: frequently co-ordered product pairs
WITH pairs AS (
  SELECT a.product_id AS product_a, b.product_id AS product_b, a.order_id
  FROM order_items a
  JOIN order_items b
    ON a.order_id = b.order_id AND a.product_id < b.product_id
)
SELECT pa.product_a,
       pb.product_name AS product_a_name,
       pb2.product_name AS product_b_name,
       count(*) AS coorders
FROM pairs pa
JOIN products pb ON pa.product_a = pb.product_id
JOIN products pb2 ON pa.product_b = pb2.product_id
GROUP BY pa.product_a, pb.product_name, pb2.product_name
HAVING count(*) >= 3
ORDER BY coorders DESC, product_a_name, product_b_name
LIMIT 20;

-- 7) Geo revenue: country-state-city breakdown
SELECT shipping_country,
       shipping_state,
       shipping_city,
       sum(total_amount) AS revenue
FROM orders
WHERE status IN ('SHIPPED', 'DELIVERED')
GROUP BY shipping_country, shipping_state, shipping_city
ORDER BY revenue DESC;

-- 8) Active vs inactive products share of revenue
WITH item_revenue AS (
  SELECT oi.product_id, sum(oi.line_total) AS revenue
  FROM order_items oi
  GROUP BY oi.product_id
)
SELECT case when p.active then 'Active' else 'Inactive' end AS product_status,
       sum(ir.revenue) AS revenue
FROM item_revenue ir
JOIN products p ON ir.product_id = p.product_id
GROUP BY case when p.active then 'Active' else 'Inactive' end;
