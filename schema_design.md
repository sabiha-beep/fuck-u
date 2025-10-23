# E-Commerce Data Warehouse Schema Design

## Overview
This data warehouse is designed for an e-commerce platform to analyze customer behavior, product performance, and sales trends. The schema follows a star schema pattern with fact and dimension tables.

## Table Design

### 1. customers (Dimension Table)
- **customer_id** (INT) - Primary key
- **first_name** (STRING) - Customer first name
- **last_name** (STRING) - Customer last name
- **email** (STRING) - Customer email address
- **registration_date** (DATE) - Account creation date
- **city** (STRING) - Customer city
- **state** (STRING) - Customer state
- **country** (STRING) - Customer country
- **age** (INT) - Customer age
- **gender** (STRING) - Customer gender

### 2. products (Dimension Table)
- **product_id** (INT) - Primary key
- **product_name** (STRING) - Product name
- **category** (STRING) - Product category
- **subcategory** (STRING) - Product subcategory
- **brand** (STRING) - Product brand
- **price** (DECIMAL(10,2)) - Product price
- **cost** (DECIMAL(10,2)) - Product cost
- **supplier_id** (INT) - Supplier identifier
- **launch_date** (DATE) - Product launch date
- **status** (STRING) - Product status (Active/Discontinued)

### 3. orders (Fact Table)
- **order_id** (INT) - Primary key
- **customer_id** (INT) - Foreign key to customers
- **product_id** (INT) - Foreign key to products
- **order_date** (DATE) - Order date
- **quantity** (INT) - Quantity ordered
- **unit_price** (DECIMAL(10,2)) - Price per unit at time of order
- **discount_percent** (DECIMAL(5,2)) - Discount applied
- **shipping_cost** (DECIMAL(8,2)) - Shipping cost
- **order_status** (STRING) - Order status
- **payment_method** (STRING) - Payment method used

## Relationships
- orders.customer_id → customers.customer_id (Many-to-One)
- orders.product_id → products.product_id (Many-to-One)

## Data Complexity Features
1. **Temporal Analysis**: Date fields enable time-series analysis
2. **Geographic Analysis**: Customer location data for regional insights
3. **Product Hierarchy**: Category/subcategory for drill-down analysis
4. **Financial Metrics**: Price, cost, discount for profitability analysis
5. **Customer Segmentation**: Age, gender, registration date for demographics
6. **Operational Metrics**: Order status, payment methods for process analysis