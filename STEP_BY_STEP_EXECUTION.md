# Step-by-Step Execution Guide for Hadoop VM

## Prerequisites
- Hadoop VM running and accessible
- Hive installed and configured
- Sufficient HDFS storage space

---

## PART 1: Setup and Data Preparation

### 1. Transfer Files to Your VM
```bash
# Use SCP or your VM's file transfer method to copy these files:
# - hive_schema.sql
# - data_customers.csv
# - data_products.csv
# - data_orders.csv
# - hive_queries.sql
```

### 2. Start Hadoop Services
```bash
# If not already running
start-dfs.sh
start-yarn.sh

# Verify services are running
jps
# Should show: NameNode, DataNode, ResourceManager, NodeManager
```

### 3. Start Hive
```bash
hive
```

---

## PART 2: Create Database and Tables

### 4. Execute Schema Creation
**SCREENSHOT 1**: Show this command and output
```sql
SOURCE /path/to/hive_schema.sql;

-- Or manually execute:
CREATE DATABASE IF NOT EXISTS ecommerce_dw;
USE ecommerce_dw;

-- Then create each table (see hive_schema.sql)
```

### 5. Verify Tables Created
**SCREENSHOT 2**: Capture table list
```sql
SHOW TABLES;
```

### 6. Examine Table Structures
**SCREENSHOT 3**: Show structure of all tables
```sql
DESCRIBE customers;
DESCRIBE products;
DESCRIBE orders;
```

---

## PART 3: Load Data into Tables

### 7. Upload CSV Files to HDFS
Exit Hive temporarily (type `exit;`) and run:
```bash
# Create directory in HDFS
hdfs dfs -mkdir -p /user/hive/warehouse/ecommerce_dw.db/data

# Upload data files
hdfs dfs -put data_customers.csv /user/hive/warehouse/ecommerce_dw.db/data/
hdfs dfs -put data_products.csv /user/hive/warehouse/ecommerce_dw.db/data/
hdfs dfs -put data_orders.csv /user/hive/warehouse/ecommerce_dw.db/data/

# Verify upload
hdfs dfs -ls /user/hive/warehouse/ecommerce_dw.db/data/
```
**SCREENSHOT 4**: Capture HDFS file listing

### 8. Load Data into Hive Tables
Start Hive again and execute:
**SCREENSHOT 5**: Show data loading process
```sql
USE ecommerce_dw;

LOAD DATA INPATH '/user/hive/warehouse/ecommerce_dw.db/data/data_customers.csv' 
INTO TABLE customers;

LOAD DATA INPATH '/user/hive/warehouse/ecommerce_dw.db/data/data_products.csv' 
INTO TABLE products;

LOAD DATA INPATH '/user/hive/warehouse/ecommerce_dw.db/data/data_orders.csv' 
INTO TABLE orders;
```

### 9. Verify Data Loaded Successfully
**SCREENSHOT 6**: Show record counts
```sql
SELECT COUNT(*) FROM customers;  -- Should show 20
SELECT COUNT(*) FROM products;   -- Should show 15
SELECT COUNT(*) FROM orders;     -- Should show 25
```

**SCREENSHOT 7**: Show sample data
```sql
SELECT * FROM customers LIMIT 5;
SELECT * FROM products LIMIT 5;
SELECT * FROM orders LIMIT 5;
```

---

## PART 4: Execute Analytical Queries

### 10. Execute Query 1: Revenue by Category
**SCREENSHOT 8**: 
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

### 11. Execute Query 2: Top 5 Customers
**SCREENSHOT 9**:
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

### 12. Execute Query 3: Product Performance
**SCREENSHOT 10**:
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

### 13. Execute Query 4: Monthly Trends
**SCREENSHOT 11**:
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

### 14. Execute Query 5: Customer Segmentation
**SCREENSHOT 12**:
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

### 15. Execute Query 6: Payment Preferences
**SCREENSHOT 13**:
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

### 16. Execute Query 7: Order Status Distribution
**SCREENSHOT 14**:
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

### 17. Execute Query 8: Low Stock Alert
**SCREENSHOT 15**:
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

---

## PART 5: System Verification

### 18. Prove Hive Environment
**SCREENSHOT 16**: Capture system information
```sql
-- Show Hive version
SELECT version();

-- Show database location
DESCRIBE DATABASE ecommerce_dw;

-- Show your VM hostname/environment
!hostname;
```

---

## Screenshot Checklist for Assignment

Make sure your screenshots show:
- [ ] Terminal/command prompt showing Hadoop VM environment
- [ ] Hive prompt (hive>)
- [ ] Database and table creation outputs
- [ ] HDFS file listings
- [ ] Data loading confirmations
- [ ] Row counts showing 20+15+25 = 60 total records
- [ ] Sample data from each table
- [ ] All 8 query executions with complete results
- [ ] System version information proving Hive usage
- [ ] Timestamps or session info showing real execution

---

## Troubleshooting Tips

**If data doesn't load:**
- Check CSV file format (no headers in data files)
- Verify HDFS paths are correct
- Ensure comma delimiter matches table definition

**If queries fail:**
- Verify all tables have data (SELECT COUNT(*))
- Check for typos in column names
- Ensure you're in the correct database (USE ecommerce_dw;)

**For screenshots:**
- Use full-screen terminal for readability
- Ensure VM environment info is visible
- Capture complete query output (scroll if needed)
