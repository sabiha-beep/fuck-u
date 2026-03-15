# E-Commerce Hive Data Warehouse

## Overview

This project implements a comprehensive e-commerce data warehouse using Apache Hive on Hadoop. The warehouse is designed to analyze customer behavior, product performance, sales trends, and operational metrics through a star schema architecture.

## Architecture

### Schema Design
- **Star Schema Pattern**: Optimized for analytical queries
- **3 Tables**: 2 dimension tables + 1 fact table
- **95+ Records**: Comprehensive sample data across all tables

### Tables Structure

#### 1. Customers (Dimension Table) - 20 Records
- Customer demographics and registration information
- Fields: customer_id, first_name, last_name, email, registration_date, city, state, country, age, gender

#### 2. Products (Dimension Table) - 20 Records  
- Product catalog with pricing and supplier information
- Fields: product_id, product_name, category, subcategory, brand, price, cost, supplier_id, launch_date, status

#### 3. Orders (Fact Table) - 55 Records
- Transaction details and business metrics
- Fields: order_id, customer_id, product_id, order_date, quantity, unit_price, discount_percent, shipping_cost, order_status, payment_method

## Project Structure

```
/workspace/
├── README.md                          # This file
├── schema_design.md                   # Detailed schema documentation
├── setup_hive_warehouse.sh           # Automated setup script
├── run_individual_queries.sh         # Interactive query execution
├── data/                             # Sample data files
│   ├── customers.csv                 # Customer dimension data
│   ├── products.csv                  # Product dimension data
│   └── orders.csv                    # Orders fact data
└── hive_scripts/                     # Hive SQL scripts
    ├── 01_create_tables.hql          # Database and table creation
    ├── 02_load_data.hql              # Data loading and verification
    └── 03_analytical_queries.hql     # 8 analytical queries
```

## Prerequisites

### System Requirements
- Hadoop cluster (single-node or multi-node)
- Apache Hive installed and configured
- Java 8 or higher
- Sufficient HDFS storage (minimum 1GB recommended)

### Services Required
```bash
# Start Hadoop services
start-dfs.sh
start-yarn.sh

# Verify services are running
jps
# Should show: NameNode, DataNode, ResourceManager, NodeManager
```

## Quick Start

### Option 1: Automated Setup (Recommended)
```bash
# Clone or navigate to the project directory
cd /workspace

# Run the automated setup script
./setup_hive_warehouse.sh
```

### Option 2: Manual Setup
```bash
# 1. Create database and tables
hive -f hive_scripts/01_create_tables.hql

# 2. Load data
hive -f hive_scripts/02_load_data.hql

# 3. Run analytical queries
hive -f hive_scripts/03_analytical_queries.hql
```

### Option 3: Interactive Query Execution
```bash
# Run individual queries interactively
./run_individual_queries.sh
```

## Analytical Queries

The warehouse includes 8 sophisticated analytical queries demonstrating various data analysis capabilities:

### 1. Customer Lifetime Value Analysis
- **Purpose**: Identify high-value customers and segment customer base
- **Complexity**: Multi-table joins, aggregations, customer segmentation
- **Key Metrics**: Total revenue, average order value, customer lifespan, value segments

### 2. Product Performance Dashboard
- **Purpose**: Analyze product sales performance and profitability
- **Complexity**: Category-level analysis, profit margin calculations
- **Key Metrics**: Gross revenue, profit margins, units sold by category

### 3. Time Series Sales Analysis
- **Purpose**: Track sales trends over time with growth metrics
- **Complexity**: Temporal analysis, window functions, growth calculations
- **Key Metrics**: Monthly revenue, growth rates, seasonal patterns

### 4. Geographic Sales Distribution
- **Purpose**: Analyze regional sales performance and customer distribution
- **Complexity**: Geographic aggregation, ranking, market penetration
- **Key Metrics**: Revenue by state, customer density, regional rankings

### 5. Customer Behavior Analysis
- **Purpose**: Understand customer demographics and payment preferences
- **Complexity**: Age segmentation, behavioral analysis, payment method analysis
- **Key Metrics**: Age group performance, payment method preferences, spending patterns

### 6. Inventory and Supplier Analysis
- **Purpose**: Evaluate supplier performance and inventory management
- **Complexity**: Supply chain analysis, performance categorization
- **Key Metrics**: Supplier volume, profit per supplier, performance classification

### 7. Order Status and Fulfillment Analysis
- **Purpose**: Monitor operational efficiency and order processing
- **Complexity**: Status analysis, fulfillment metrics, operational KPIs
- **Key Metrics**: Order status distribution, fulfillment rates, processing efficiency

### 8. Advanced Product Recommendation Analysis
- **Purpose**: Identify cross-selling opportunities and product associations
- **Complexity**: Market basket analysis, product correlation, recommendation engine
- **Key Metrics**: Product co-purchase patterns, cross-category relationships

## Data Quality Features

### Referential Integrity
- Foreign key relationships between orders and dimension tables
- Data validation checks included in loading scripts

### Data Variety
- **Temporal Data**: Date fields for time-series analysis
- **Geographic Data**: Multi-level location hierarchy (city, state, country)
- **Categorical Data**: Product categories, customer segments, order statuses
- **Numerical Data**: Prices, quantities, discounts, metrics
- **Textual Data**: Names, emails, product descriptions

### Business Complexity
- **Multi-dimensional Analysis**: Customer, product, time, geography
- **Financial Calculations**: Revenue, profit, discounts, shipping
- **Operational Metrics**: Order status, fulfillment, inventory
- **Customer Analytics**: Segmentation, lifetime value, behavior

## Usage Examples

### Basic Data Exploration
```sql
-- Connect to Hive
hive

-- Use the data warehouse
USE ecommerce_dw;

-- View all tables
SHOW TABLES;

-- Check data counts
SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM products; 
SELECT COUNT(*) FROM orders;

-- Sample data review
SELECT * FROM customers LIMIT 5;
```

### Running Specific Queries
```sql
-- Customer analysis
SELECT 
    c.state,
    COUNT(*) as customers,
    AVG(c.age) as avg_age
FROM customers c
GROUP BY c.state
ORDER BY customers DESC;

-- Product performance
SELECT 
    p.category,
    SUM(o.quantity) as units_sold,
    SUM(o.quantity * o.unit_price) as revenue
FROM products p
JOIN orders o ON p.product_id = o.product_id
GROUP BY p.category
ORDER BY revenue DESC;
```

## Troubleshooting

### Common Issues

#### 1. Hive Service Not Available
```bash
# Check if Hive is installed
which hive

# Check Hadoop services
jps

# Start missing services
start-dfs.sh
start-yarn.sh
```

#### 2. Permission Issues
```bash
# Fix HDFS permissions
hdfs dfs -chmod -R 755 /user/hive/warehouse
hdfs dfs -chown -R $USER:$USER /user/hive/warehouse
```

#### 3. Data Loading Errors
```bash
# Verify data file paths
ls -la /workspace/data/

# Check HDFS directories
hdfs dfs -ls /user/hive/warehouse/ecommerce_dw.db/
```

#### 4. Query Execution Issues
```bash
# Check table existence
hive -e "USE ecommerce_dw; SHOW TABLES;"

# Verify data loading
hive -e "USE ecommerce_dw; SELECT COUNT(*) FROM orders;"
```

## Performance Considerations

### Optimization Techniques Used
- **Partitioning**: Ready for date-based partitioning on order_date
- **File Format**: TextFile for compatibility, can be upgraded to ORC/Parquet
- **Indexing**: Suitable for creating indexes on frequently queried columns
- **Bucketing**: Can be implemented on customer_id and product_id for joins

### Scalability Features
- **Schema Design**: Star schema optimized for analytical queries
- **Data Types**: Appropriate data types for storage efficiency
- **Query Optimization**: Efficient joins and aggregations
- **Extensibility**: Easy to add new dimensions and facts

## Monitoring and Maintenance

### Data Quality Checks
```sql
-- Check for data anomalies
SELECT COUNT(*) as null_customers FROM orders WHERE customer_id IS NULL;
SELECT COUNT(*) as null_products FROM orders WHERE product_id IS NULL;

-- Verify referential integrity
SELECT COUNT(*) as orphaned_orders 
FROM orders o 
LEFT JOIN customers c ON o.customer_id = c.customer_id 
WHERE c.customer_id IS NULL;
```

### Performance Monitoring
```sql
-- Query execution statistics
SET hive.exec.compress.output=true;
SET mapred.output.compression.codec=org.apache.hadoop.io.compress.GzipCodec;

-- Enable query result caching
SET hive.query.result.fileformat=SequenceFile;
```

## Future Enhancements

### Potential Improvements
1. **Real-time Data Integration**: Implement streaming data ingestion
2. **Advanced Analytics**: Add machine learning models for predictions
3. **Data Governance**: Implement data lineage and quality monitoring
4. **Performance Optimization**: Convert to columnar storage (ORC/Parquet)
5. **Security**: Add role-based access control and data encryption
6. **Visualization**: Integrate with BI tools (Tableau, Power BI)

### Additional Dimensions
- **Time Dimension**: Detailed date hierarchy (year, quarter, month, week, day)
- **Geography Dimension**: Enhanced location data with coordinates
- **Product Hierarchy**: Multi-level category structure
- **Customer Segments**: Advanced segmentation based on behavior

## Contact and Support

This data warehouse implementation demonstrates enterprise-level data modeling and analytical capabilities using Apache Hive. The design follows best practices for dimensional modeling and provides a solid foundation for business intelligence and analytics.

For questions or issues, refer to the troubleshooting section or consult the Hadoop/Hive documentation.