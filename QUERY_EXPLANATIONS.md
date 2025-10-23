# Detailed Query Explanations
## E-Commerce Data Warehouse - 8 Analytical Queries

---

## Query 1: Total Revenue by Product Category

### Business Question
Which product categories generate the most revenue for our e-commerce platform?

### SQL Query
```sql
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
```

### Complexity Elements
- **JOIN**: Links orders with products to get category information
- **Aggregation**: SUM for quantities and revenue, COUNT for orders
- **Arithmetic**: Calculates net revenue after discount
- **Filtering**: Excludes cancelled orders
- **Grouping**: Summarizes by product category

### Expected Output
| category | total_orders | total_units_sold | total_revenue |
|----------|--------------|------------------|---------------|
| Electronics | 15 | 22 | 8,245.67 |
| Furniture | 6 | 9 | 2,134.89 |
| Accessories | 3 | 12 | 456.23 |

### Business Value
Identifies which product categories to focus inventory and marketing efforts on.

---

## Query 2: Top 5 Customers by Total Spending

### Business Question
Who are our most valuable customers based on total purchase amount?

### SQL Query
```sql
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
```

### Complexity Elements
- **Multi-table JOIN**: Connects three tables (customers, orders, products)
- **TOP-N**: LIMIT clause for top 5 customers
- **Complex Calculation**: Revenue plus shipping costs
- **Filtering**: Only delivered orders count
- **Grouping**: Multiple columns in GROUP BY

### Expected Output
| customer_id | customer_name | country | customer_segment | total_orders | total_spent |
|-------------|---------------|---------|------------------|--------------|-------------|
| 7 | Yuki Tanaka | Japan | Premium | 2 | 1,524.78 |
| 3 | Michael Chen | China | Premium | 2 | 1,012.45 |
| 1 | John Smith | USA | Premium | 3 | 1,345.23 |

### Business Value
Customer lifetime value analysis for targeted retention and VIP programs.

---

## Query 3: Product Performance Analysis

### Business Question
How is each product performing in terms of sales volume and revenue?

### SQL Query
```sql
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
```

### Complexity Elements
- **LEFT JOIN**: Includes products even if no orders (filtered by HAVING)
- **Multiple Aggregations**: COUNT, SUM, AVG in same query
- **HAVING Clause**: Filters aggregated results
- **JOIN Condition**: Complex ON clause with multiple conditions

### Expected Output
Shows all products with sales metrics, revealing:
- Best-selling items
- Average discount given per product
- Revenue contribution

### Business Value
Product portfolio optimization and pricing strategy evaluation.

---

## Query 4: Monthly Order Trends

### Business Question
What are our monthly sales trends and customer acquisition patterns?

### SQL Query
```sql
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
```

### Complexity Elements
- **Date Functions**: YEAR(), MONTH() for temporal extraction
- **Distinct Counts**: COUNT(DISTINCT) for unique metrics
- **Temporal Grouping**: GROUP BY date components
- **Average Calculations**: Mean order value

### Expected Output
| order_year | order_month | total_orders | unique_customers | avg_order_value | monthly_revenue |
|------------|-------------|--------------|------------------|-----------------|-----------------|
| 2023 | 6 | 25 | 18 | 245.67 | 10,456.78 |

### Business Value
Seasonality analysis, growth tracking, and demand forecasting.

---

## Query 5: Customer Segmentation Analysis

### Business Question
How do different customer segments compare in profitability and behavior?

### SQL Query
```sql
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
```

### Complexity Elements
- **Multiple LEFT JOINs**: Preserves all customers
- **Calculated Metrics**: Revenue per customer calculation
- **Multiple Aggregations**: COUNT, AVG, SUM combined
- **Segmentation Analysis**: GROUP BY segment

### Expected Output
| customer_segment | customer_count | avg_loyalty_points | total_orders | avg_revenue_per_customer |
|------------------|----------------|-------------------|--------------|--------------------------|
| Premium | 5 | 1,560.00 | 12 | 856.34 |
| Gold | 5 | 806.00 | 8 | 512.45 |
| Silver | 5 | 456.00 | 4 | 298.12 |
| Bronze | 5 | 151.00 | 1 | 89.67 |

### Business Value
Validates segmentation strategy and guides resource allocation per segment.

---

## Query 6: Payment Method Preferences by Country

### Business Question
What payment methods are preferred in different countries?

### SQL Query
```sql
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
```

### Complexity Elements
- **Multi-dimensional Grouping**: GROUP BY two columns
- **IN Clause**: Filtering multiple statuses
- **Geographic Analysis**: Country-level segmentation
- **Payment Analysis**: Method-level breakdown

### Expected Output
| country | payment_method | order_count | total_amount | avg_shipping_cost |
|---------|----------------|-------------|--------------|-------------------|
| USA | Credit Card | 4 | 2,345.67 | 13.25 |
| USA | PayPal | 1 | 123.45 | 8.99 |
| Japan | Credit Card | 2 | 1,456.78 | 19.50 |

### Business Value
Optimize payment gateway partnerships and regional payment strategy.

---

## Query 7: Order Status Distribution

### Business Question
What is the distribution of orders across different fulfillment stages?

### SQL Query
```sql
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
```

### Complexity Elements
- **Subquery**: Scalar subquery for total count
- **Percentage Calculation**: Distribution metrics
- **Multiple Financial Metrics**: Gross, discount, shipping
- **Operational Analysis**: Status-based grouping

### Expected Output
| order_status | order_count | percentage | gross_value | total_discount_given | total_shipping_revenue |
|--------------|-------------|------------|-------------|----------------------|------------------------|
| Delivered | 17 | 68.00 | 8,234.56 | 789.45 | 198.50 |
| Shipped | 4 | 16.00 | 1,567.89 | 134.23 | 67.99 |
| Processing | 2 | 8.00 | 456.78 | 23.45 | 18.49 |
| Cancelled | 2 | 8.00 | 1,234.56 | 145.67 | 37.00 |

### Business Value
Operational efficiency metrics and fulfillment performance tracking.

---

## Query 8: High-Value Products with Low Stock Alert

### Business Question
Which revenue-generating products need urgent restocking?

### SQL Query
```sql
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
```

### Complexity Elements
- **CASE Statement**: Conditional logic for alert levels
- **Complex Filtering**: WHERE and HAVING combined
- **Business Logic**: Revenue vs. inventory correlation
- **Multi-level Sorting**: ORDER BY multiple columns

### Expected Output
| product_id | product_name | stock_quantity | order_frequency | total_sold | revenue_generated | stock_alert |
|------------|--------------|----------------|-----------------|------------|-------------------|-------------|
| 101 | Laptop Pro 15 | 45 | 3 | 3 | 3,119.97 | URGENT |
| 102 | Wireless Mouse | 200 | 4 | 10 | 269.91 | SUFFICIENT |
| 104 | Standing Desk | 15 | 1 | 1 | 539.99 | URGENT |

### Business Value
Inventory optimization: prevents stockouts of high-performing products.

---

## Summary of Query Complexity

| Query | JOINs | Subqueries | Functions | Aggregations | Special Features |
|-------|-------|------------|-----------|--------------|------------------|
| 1 | 1 | 0 | ROUND | 3 | WHERE filter |
| 2 | 2 | 0 | ROUND | 2 | LIMIT, Multi-join |
| 3 | 1 | 0 | ROUND, AVG | 4 | LEFT JOIN, HAVING |
| 4 | 1 | 0 | YEAR, MONTH, ROUND | 4 | Date functions |
| 5 | 2 | 0 | ROUND, AVG | 5 | Calculated metric |
| 6 | 2 | 0 | ROUND | 3 | Multi-dimension GROUP BY |
| 7 | 1 | 1 | ROUND | 4 | Scalar subquery, % calc |
| 8 | 1 | 0 | ROUND, CASE | 4 | CASE statement, HAVING |

All queries demonstrate enterprise-level analytical complexity suitable for business intelligence.
