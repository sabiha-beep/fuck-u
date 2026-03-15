#!/bin/bash

# ========================================
# Individual Query Execution Script
# E-Commerce Hive Data Warehouse
# ========================================

echo "=========================================="
echo "E-Commerce Analytics - Individual Queries"
echo "=========================================="

# Function to execute individual query
run_query() {
    local query_num=$1
    local query_name=$2
    local query_sql=$3
    
    echo ""
    echo ">>> EXECUTING QUERY $query_num: $query_name"
    echo "----------------------------------------"
    echo "SQL: $query_sql"
    echo ""
    
    # Create temporary file for the query
    temp_file="/tmp/hive_query_$query_num.hql"
    echo "USE ecommerce_dw;" > "$temp_file"
    echo "$query_sql" >> "$temp_file"
    
    # Execute the query
    if hive -f "$temp_file"; then
        echo "✓ Query $query_num completed successfully"
    else
        echo "✗ Query $query_num failed"
    fi
    
    # Clean up
    rm -f "$temp_file"
    echo "----------------------------------------"
}

# Check if database exists
echo "Checking if ecommerce_dw database exists..."
if hive -e "SHOW DATABASES;" | grep -q "ecommerce_dw"; then
    echo "✓ Database ecommerce_dw found"
else
    echo "✗ Database ecommerce_dw not found. Please run setup script first."
    exit 1
fi

# Menu for query selection
while true; do
    echo ""
    echo "=========================================="
    echo "Select a query to execute:"
    echo "=========================================="
    echo "1. Customer Lifetime Value Analysis"
    echo "2. Product Performance Dashboard"
    echo "3. Time Series Sales Analysis"
    echo "4. Geographic Sales Distribution"
    echo "5. Customer Behavior Analysis"
    echo "6. Inventory and Supplier Analysis"
    echo "7. Order Status and Fulfillment Analysis"
    echo "8. Advanced Product Recommendation Analysis"
    echo "9. Run ALL queries"
    echo "0. Exit"
    echo ""
    read -p "Enter your choice (0-9): " choice
    
    case $choice in
        1)
            run_query 1 "Customer Lifetime Value Analysis" "
            SELECT 
                c.customer_id,
                CONCAT(c.first_name, ' ', c.last_name) as customer_name,
                c.city,
                c.state,
                COUNT(DISTINCT o.order_id) as total_orders,
                SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100) + o.shipping_cost) as total_revenue,
                AVG(o.quantity * o.unit_price * (1 - o.discount_percent/100) + o.shipping_cost) as avg_order_value,
                CASE 
                    WHEN SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100) + o.shipping_cost) > 2000 THEN 'High Value'
                    WHEN SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100) + o.shipping_cost) > 1000 THEN 'Medium Value'
                    ELSE 'Low Value'
                END as customer_segment
            FROM customers c
            JOIN orders o ON c.customer_id = o.customer_id
            WHERE o.order_status = 'Delivered'
            GROUP BY c.customer_id, c.first_name, c.last_name, c.city, c.state
            HAVING COUNT(DISTINCT o.order_id) >= 2
            ORDER BY total_revenue DESC
            LIMIT 10;"
            ;;
        2)
            run_query 2 "Product Performance Dashboard" "
            SELECT 
                p.category,
                p.subcategory,
                p.brand,
                COUNT(DISTINCT o.order_id) as total_orders,
                SUM(o.quantity) as total_units_sold,
                ROUND(SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100)), 2) as gross_revenue,
                ROUND((SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100)) - SUM(o.quantity * p.cost)) / 
                      SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100)) * 100, 2) as profit_margin_percent
            FROM products p
            JOIN orders o ON p.product_id = o.product_id
            WHERE o.order_status IN ('Delivered', 'Shipped')
            GROUP BY p.category, p.subcategory, p.brand
            ORDER BY gross_revenue DESC;"
            ;;
        3)
            run_query 3 "Time Series Sales Analysis" "
            SELECT 
                YEAR(o.order_date) as year,
                MONTH(o.order_date) as month,
                COUNT(DISTINCT o.order_id) as orders_count,
                SUM(o.quantity) as units_sold,
                ROUND(SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100)), 2) as monthly_revenue,
                COUNT(DISTINCT o.customer_id) as unique_customers,
                ROUND(SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100)) / COUNT(DISTINCT o.order_id), 2) as avg_order_value
            FROM orders o
            WHERE o.order_status = 'Delivered'
            GROUP BY YEAR(o.order_date), MONTH(o.order_date)
            ORDER BY year, month;"
            ;;
        4)
            run_query 4 "Geographic Sales Distribution" "
            SELECT 
                c.state,
                COUNT(DISTINCT c.customer_id) as total_customers,
                COUNT(DISTINCT o.order_id) as total_orders,
                ROUND(SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100)), 2) as total_revenue,
                ROUND(AVG(c.age), 1) as avg_customer_age,
                ROUND(SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100)) / COUNT(DISTINCT c.customer_id), 2) as revenue_per_customer
            FROM customers c
            JOIN orders o ON c.customer_id = o.customer_id
            WHERE o.order_status = 'Delivered'
            GROUP BY c.state
            HAVING COUNT(DISTINCT o.order_id) >= 2
            ORDER BY total_revenue DESC;"
            ;;
        5)
            run_query 5 "Customer Behavior Analysis" "
            SELECT 
                CASE 
                    WHEN c.age < 25 THEN '18-24'
                    WHEN c.age < 35 THEN '25-34'
                    WHEN c.age < 45 THEN '35-44'
                    ELSE '45+'
                END as age_group,
                c.gender,
                o.payment_method,
                COUNT(DISTINCT o.order_id) as orders_count,
                ROUND(AVG(o.quantity * o.unit_price * (1 - o.discount_percent/100)), 2) as avg_order_value,
                ROUND(SUM(o.quantity * o.unit_price * (1 - o.discount_percent/100)), 2) as total_revenue
            FROM customers c
            JOIN orders o ON c.customer_id = o.customer_id
            WHERE o.order_status IN ('Delivered', 'Shipped')
            GROUP BY 
                CASE 
                    WHEN c.age < 25 THEN '18-24'
                    WHEN c.age < 35 THEN '25-34'
                    WHEN c.age < 45 THEN '35-44'
                    ELSE '45+'
                END, c.gender, o.payment_method
            ORDER BY total_revenue DESC;"
            ;;
        6)
            run_query 6 "Inventory and Supplier Analysis" "
            SELECT 
                p.supplier_id,
                p.category,
                COUNT(DISTINCT p.product_id) as products_supplied,
                SUM(o.quantity) as total_units_sold,
                ROUND(SUM(o.quantity * p.price), 2) as total_retail_value,
                ROUND(AVG(p.price - p.cost), 2) as avg_profit_per_unit,
                CASE 
                    WHEN SUM(o.quantity) > 10 THEN 'High Volume'
                    WHEN SUM(o.quantity) > 5 THEN 'Medium Volume'
                    ELSE 'Low Volume'
                END as supplier_performance
            FROM products p
            JOIN orders o ON p.product_id = o.product_id
            WHERE o.order_status = 'Delivered' AND p.status = 'Active'
            GROUP BY p.supplier_id, p.category
            ORDER BY total_retail_value DESC;"
            ;;
        7)
            run_query 7 "Order Status and Fulfillment Analysis" "
            SELECT 
                o.order_status,
                o.payment_method,
                COUNT(*) as order_count,
                ROUND(AVG(o.quantity * o.unit_price * (1 - o.discount_percent/100) + o.shipping_cost), 2) as avg_order_value,
                ROUND(AVG(o.shipping_cost), 2) as avg_shipping_cost,
                ROUND(AVG(o.discount_percent), 2) as avg_discount_percent
            FROM orders o
            GROUP BY o.order_status, o.payment_method
            ORDER BY order_count DESC;"
            ;;
        8)
            run_query 8 "Advanced Product Recommendation Analysis" "
            SELECT 
                p1.product_name as product_a,
                p2.product_name as product_b,
                COUNT(DISTINCT o1.customer_id) as customers_bought_both,
                CASE 
                    WHEN p1.category = p2.category THEN 'Same Category'
                    ELSE 'Cross Category'
                END as relationship_type
            FROM orders o1
            JOIN orders o2 ON o1.customer_id = o2.customer_id AND o1.product_id < o2.product_id
            JOIN products p1 ON o1.product_id = p1.product_id
            JOIN products p2 ON o2.product_id = p2.product_id
            WHERE o1.order_status = 'Delivered' AND o2.order_status = 'Delivered'
            GROUP BY p1.product_name, p2.product_name, p1.category, p2.category
            HAVING COUNT(DISTINCT o1.customer_id) >= 2
            ORDER BY customers_bought_both DESC
            LIMIT 15;"
            ;;
        9)
            echo "Running ALL queries..."
            hive -f /workspace/hive_scripts/03_analytical_queries.hql
            ;;
        0)
            echo "Exiting..."
            break
            ;;
        *)
            echo "Invalid choice. Please enter a number between 0-9."
            ;;
    esac
done

echo ""
echo "=========================================="
echo "Query execution completed!"
echo "=========================================="