# Hive Data Warehouse Implementation Guide
## E-Commerce Analytics System

---

## 1. OVERVIEW & DESIGN RATIONALE (100 words)

This data warehouse implements an e-commerce analytics system using Apache Hive, designed to analyze customer purchasing behavior, product performance, and sales trends. The schema follows a star schema pattern with three interconnected tables: Customers (dimension), Products (dimension), and Orders (fact table). This design enables complex analytical queries while maintaining data integrity through normalized relationships. The warehouse contains 60 records total (20 customers, 15 products, 25 orders), providing sufficient data variety to demonstrate meaningful analytics. The chosen domain allows for diverse query types including aggregations, joins, time-series analysis, and business intelligence metrics.

---

## 2. TABLE DESIGN (120 words)

### 2.1 Customers Table (Dimension)
**Purpose**: Stores customer profile and segmentation data  
**Key Fields**:
- `customer_id` (INT): Primary key
- `customer_name` (STRING): Full name
- `email` (STRING): Contact information
- `country`, `city` (STRING): Geographic segmentation
- `registration_date` (DATE): Customer lifetime tracking
- `customer_segment` (STRING): Business tier (Premium/Gold/Silver/Bronze)
- `loyalty_points` (INT): Retention metric

### 2.2 Products Table (Dimension)
**Purpose**: Product catalog and inventory management  
**Key Fields**:
- `product_id` (INT): Primary key
- `product_name` (STRING): Product identifier
- `category`, `subcategory` (STRING): Product classification
- `unit_price` (DECIMAL): Pricing information
- `supplier` (STRING): Supply chain tracking
- `stock_quantity` (INT): Inventory levels
- `launch_date` (DATE): Product lifecycle

### 2.3 Orders Table (Fact)
**Purpose**: Transactional data capturing sales events  
**Key Fields**:
- `order_id` (INT): Primary key
- `customer_id`, `product_id` (INT): Foreign keys
- `order_date` (DATE): Temporal dimension
- `quantity` (INT): Order volume
- `discount_percent` (DECIMAL): Promotional analysis
- `shipping_cost` (DECIMAL): Logistics costs
- `payment_method` (STRING): Payment analytics
- `order_status` (STRING): Fulfillment tracking

---

## 3. IMPLEMENTATION STEPS (150 words)

### Step 1: Prepare Environment
```bash
# Start Hadoop services
start-dfs.sh
start-yarn.sh

# Start Hive
hive
```

### Step 2: Create Tables
Execute `hive_schema.sql` in Hive CLI:
```bash
hive -f hive_schema.sql
```
This creates the database `ecommerce_dw` and three tables with appropriate field delimiters and storage formats.

### Step 3: Upload Data to HDFS
```bash
# Create HDFS directory
hdfs dfs -mkdir -p /user/hive/data

# Upload CSV files
hdfs dfs -put data_customers.csv /user/hive/data/
hdfs dfs -put data_products.csv /user/hive/data/
hdfs dfs -put data_orders.csv /user/hive/data/
```

### Step 4: Load Data
Modify `load_data.sql` with correct HDFS paths:
```sql
LOAD DATA INPATH '/user/hive/data/data_customers.csv' INTO TABLE customers;
```
Execute the script to populate tables.

### Step 5: Verify Data
```sql
SELECT COUNT(*) FROM customers;  -- Should return 20
SELECT COUNT(*) FROM products;   -- Should return 15
SELECT COUNT(*) FROM orders;     -- Should return 25
```

---

## 4. QUERY DESIGN & COMPLEXITY (230 words)

### Query 1: Revenue by Category
**Complexity**: JOIN, aggregation, filtering  
**Business Value**: Identifies most profitable product categories  
**Techniques**: Multi-table join, SUM aggregation, discount calculation

### Query 2: Top 5 Customers
**Complexity**: Multi-join, TOP-N, complex calculations  
**Business Value**: Customer lifetime value analysis  
**Techniques**: Three-table join, LIMIT clause, revenue computation

### Query 3: Product Performance
**Complexity**: LEFT JOIN, multiple aggregations  
**Business Value**: Product sales metrics and pricing effectiveness  
**Techniques**: Outer join, HAVING clause, average calculations

### Query 4: Monthly Trends
**Complexity**: Date functions, temporal aggregation  
**Business Value**: Seasonality and growth tracking  
**Techniques**: YEAR/MONTH extraction, GROUP BY dates, trend analysis

### Query 5: Customer Segmentation
**Complexity**: Multiple aggregations, calculated metrics  
**Business Value**: Segment profitability and behavior patterns  
**Techniques**: Per-segment metrics, average calculations, LEFT JOIN

### Query 6: Payment Preferences by Country
**Complexity**: Multi-dimensional grouping  
**Business Value**: Geographic payment method analysis  
**Techniques**: GROUP BY multiple columns, country-wise analysis

### Query 7: Order Status Distribution
**Complexity**: Percentage calculations, subqueries  
**Business Value**: Operational efficiency and fulfillment metrics  
**Techniques**: Scalar subquery, percentage computation, CASE statements

### Query 8: Low Stock Alert
**Complexity**: CASE statements, conditional logic  
**Business Value**: Inventory management and restocking priorities  
**Techniques**: Complex filtering, CASE expressions, revenue-stock correlation

---

## 5. EXECUTION INSTRUCTIONS

### Taking Screenshots
For assignment submission, capture:

1. **Database Creation**: `SHOW DATABASES;` and `USE ecommerce_dw;`
2. **Table Structure**: `DESCRIBE customers;`, `DESCRIBE products;`, `DESCRIBE orders;`
3. **Data Verification**: `SELECT * FROM customers LIMIT 5;` for each table
4. **Query Execution**: Run each query from `hive_queries.sql` individually
5. **System Info**: `SELECT version();` to prove Hive usage

### Expected Results Summary
- Query 1: 3 product categories with Electronics generating highest revenue
- Query 2: Premium customers dominating spending
- Query 3: Laptop Pro 15 as top revenue generator
- Query 4: June 2023 monthly aggregation
- Query 5: Premium segment showing highest value
- Query 6: Credit Card most popular payment method
- Query 7: Majority orders delivered successfully
- Query 8: High-revenue products needing restocking

---

**Word Count**: Approximately 600 words (excluding code)
