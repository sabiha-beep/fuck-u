# Hive Data Warehouse Design - E-commerce Retail System

## Schema Design

### Table 1: customers
- **Purpose**: Store customer information and demographics
- **Primary Key**: customer_id
- **Records**: 60+ customers
- **Fields**:
  - customer_id (BIGINT) - Primary key
  - first_name (STRING) - Customer first name
  - last_name (STRING) - Customer last name
  - email (STRING) - Customer email
  - phone (STRING) - Phone number
  - city (STRING) - Customer city
  - state (STRING) - Customer state
  - country (STRING) - Customer country
  - registration_date (DATE) - When customer registered
  - customer_tier (STRING) - Bronze, Silver, Gold, Platinum
  - total_spent (DECIMAL(10,2)) - Lifetime spending

### Table 2: products
- **Purpose**: Store product catalog information
- **Primary Key**: product_id
- **Records**: 50+ products
- **Fields**:
  - product_id (BIGINT) - Primary key
  - product_name (STRING) - Product name
  - category (STRING) - Product category
  - subcategory (STRING) - Product subcategory
  - brand (STRING) - Product brand
  - price (DECIMAL(10,2)) - Product price
  - cost (DECIMAL(10,2)) - Product cost
  - stock_quantity (INT) - Available stock
  - is_active (BOOLEAN) - Whether product is active
  - created_date (DATE) - When product was added

### Table 3: orders
- **Purpose**: Store order transactions and details
- **Primary Key**: order_id
- **Foreign Keys**: customer_id, product_id
- **Records**: 80+ orders
- **Fields**:
  - order_id (BIGINT) - Primary key
  - customer_id (BIGINT) - Foreign key to customers
  - product_id (BIGINT) - Foreign key to products
  - order_date (DATE) - When order was placed
  - quantity (INT) - Quantity ordered
  - unit_price (DECIMAL(10,2)) - Price per unit at time of order
  - total_amount (DECIMAL(10,2)) - Total order amount
  - discount_percent (DECIMAL(5,2)) - Discount applied
  - shipping_cost (DECIMAL(10,2)) - Shipping cost
  - order_status (STRING) - Pending, Shipped, Delivered, Cancelled
  - payment_method (STRING) - Credit Card, PayPal, Bank Transfer

## Query Design Strategy

1. **Basic Aggregation**: Total sales by customer tier
2. **Complex Joins**: Customer purchase history with product details
3. **Time-based Analysis**: Monthly sales trends
4. **Geographic Analysis**: Sales by region/state
5. **Product Performance**: Top-selling products by category
6. **Customer Segmentation**: High-value customers analysis
7. **Financial Analysis**: Profit margins and revenue analysis
8. **Advanced Analytics**: Customer lifetime value calculation

## Data Relationships
- customers (1) -> orders (many) via customer_id
- products (1) -> orders (many) via product_id
- This creates a star schema suitable for analytical queries