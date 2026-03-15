# Hive Data Warehouse Assignment Solution
## E-Commerce Analytics System

---

## 📋 Assignment Requirements Met

✅ **Data Warehouse Design**: E-commerce system with 3 interconnected tables  
✅ **Record Count**: 60 total records (20 customers + 15 products + 25 orders)  
✅ **Query Count**: 8 analytical queries with varying complexity  
✅ **Documentation**: Complete implementation guide (~600 words)  
✅ **Variety & Complexity**: Multi-table JOINs, aggregations, date functions, CASE statements  

---

## 📁 Files Included

### Core Implementation Files
1. **hive_schema.sql** - Database and table creation DDL statements
2. **data_customers.csv** - 20 customer records
3. **data_products.csv** - 15 product records
4. **data_orders.csv** - 25 order transaction records
5. **load_data.sql** - Data loading script
6. **hive_queries.sql** - 8 analytical queries

### Documentation Files
7. **IMPLEMENTATION_GUIDE.md** - Complete assignment writeup (~600 words)
8. **STEP_BY_STEP_EXECUTION.md** - Detailed execution instructions with screenshot guidance
9. **README.md** - This file

---

## 🚀 Quick Start

### Option 1: Automated Execution
```bash
# 1. Transfer all files to your Hadoop VM
# 2. Start Hadoop and Hive
start-dfs.sh
start-yarn.sh
hive

# 3. Create database and tables
SOURCE /path/to/hive_schema.sql;

# 4. Upload data to HDFS (exit Hive first)
hdfs dfs -mkdir -p /user/hive/warehouse/ecommerce_dw.db/data
hdfs dfs -put data_*.csv /user/hive/warehouse/ecommerce_dw.db/data/

# 5. Load data (back in Hive)
SOURCE /path/to/load_data.sql;

# 6. Execute queries
SOURCE /path/to/hive_queries.sql;
```

### Option 2: Manual Execution
Follow **STEP_BY_STEP_EXECUTION.md** for detailed instructions with screenshot points.

---

## 📊 Database Schema

### Tables Overview

**1. Customers (Dimension Table)**
- 20 records
- Fields: customer_id, customer_name, email, country, city, registration_date, customer_segment, loyalty_points
- Represents customer profiles across multiple countries and segments

**2. Products (Dimension Table)**
- 15 records
- Fields: product_id, product_name, category, subcategory, unit_price, supplier, stock_quantity, launch_date
- Covers Electronics, Furniture, and Accessories categories

**3. Orders (Fact Table)**
- 25 records
- Fields: order_id, customer_id, product_id, order_date, quantity, discount_percent, shipping_cost, payment_method, order_status
- Tracks transactions with various statuses (Delivered, Shipped, Processing, Cancelled)

### Relationships
- Orders.customer_id → Customers.customer_id (Many-to-One)
- Orders.product_id → Products.product_id (Many-to-One)

---

## 🔍 Query Summary

| # | Query Name | Complexity | Key Features |
|---|------------|------------|--------------|
| 1 | Revenue by Category | Medium | JOIN, Aggregation, Filtering |
| 2 | Top 5 Customers | High | Multi-JOIN, TOP-N, Complex Calculations |
| 3 | Product Performance | Medium | LEFT JOIN, Multiple Aggregations |
| 4 | Monthly Trends | Medium | Date Functions, Temporal Analysis |
| 5 | Customer Segmentation | High | Multiple Aggregations, Calculated Metrics |
| 6 | Payment Preferences | Medium | Multi-dimensional Grouping |
| 7 | Order Status Distribution | High | Subqueries, Percentage Calculations |
| 8 | Low Stock Alert | High | CASE Statements, Complex Filtering |

---

## 📸 Screenshot Checklist

For your assignment submission, ensure screenshots show:

### Setup & Creation (3-4 screenshots)
- [ ] Database creation (`SHOW DATABASES;`)
- [ ] Table structures (`DESCRIBE customers/products/orders;`)
- [ ] HDFS file listing

### Data Loading (2-3 screenshots)
- [ ] Data loading process
- [ ] Row counts (`SELECT COUNT(*)`)
- [ ] Sample data (`SELECT * LIMIT 5`)

### Query Execution (8 screenshots)
- [ ] Query 1 results
- [ ] Query 2 results
- [ ] Query 3 results
- [ ] Query 4 results
- [ ] Query 5 results
- [ ] Query 6 results
- [ ] Query 7 results
- [ ] Query 8 results

### Verification (1-2 screenshots)
- [ ] Hive version (`SELECT version();`)
- [ ] VM/environment proof (hostname, Hive prompt)

**Total: ~15 screenshots minimum**

---

## 🎯 Marking Scheme Coverage

### a) Table Design (5 marks)
- ✅ 3 properly normalized tables
- ✅ Appropriate data types and constraints
- ✅ Clear business logic and relationships
- ✅ Comprehensive field selection

### b) Building Tables (15 marks)
- ✅ Complete DDL scripts provided
- ✅ Proper Hive syntax and formatting
- ✅ ROW FORMAT and storage specifications
- ✅ Clear comments and documentation

### c) Populating Tables (15 marks)
- ✅ 60+ records across 3 tables
- ✅ Realistic and varied data
- ✅ CSV files ready for HDFS upload
- ✅ LOAD DATA scripts provided

### d) Query Design (15 marks)
- ✅ 8 distinct analytical queries
- ✅ Variety: JOINs, aggregations, subqueries, CASE statements
- ✅ Business value for each query
- ✅ Increasing complexity demonstrated

---

## 💡 Business Insights from Queries

1. **Revenue Analysis**: Electronics category generates highest revenue
2. **Customer Value**: Premium segment customers drive most spending
3. **Product Performance**: Laptop Pro 15 is top revenue generator
4. **Temporal Trends**: All orders concentrated in June 2023
5. **Segmentation**: Premium customers show 2-3x higher lifetime value
6. **Payment Methods**: Credit cards dominate (56% of transactions)
7. **Fulfillment**: 68% delivery rate with 8% cancellations
8. **Inventory**: 5 high-revenue products need urgent restocking

---

## 📝 Word Count

**IMPLEMENTATION_GUIDE.md**: ~600 words (meets assignment requirement)

Breakdown:
- Overview: 100 words
- Table Design: 120 words
- Implementation Steps: 150 words
- Query Design: 230 words

---

## ⚙️ Technical Specifications

- **Hive Version**: Compatible with Hive 2.x and 3.x
- **Hadoop**: Requires HDFS for data storage
- **File Format**: CSV with comma delimiters
- **Storage**: TEXTFILE format for easy debugging
- **Database**: ecommerce_dw

---

## 🔧 Troubleshooting

**Problem**: Data not loading  
**Solution**: Check CSV files have no headers, verify HDFS paths

**Problem**: Query syntax errors  
**Solution**: Ensure using correct database (`USE ecommerce_dw;`)

**Problem**: JOIN returns no results  
**Solution**: Verify data loaded with `SELECT COUNT(*)`

**Problem**: Decimal calculations incorrect  
**Solution**: Hive uses DECIMAL(10,2) for precision

---

## 📞 Support

If you encounter issues:
1. Check **STEP_BY_STEP_EXECUTION.md** for detailed instructions
2. Verify all prerequisites (Hadoop running, Hive installed)
3. Ensure CSV files transferred correctly to VM
4. Check HDFS has sufficient space

---

## 📄 License

Created for academic purposes - Hive Data Warehouse Assignment  
Date: October 2025

---

**Good luck with your assignment! Follow the step-by-step guide carefully and capture all required screenshots.** 🎓
