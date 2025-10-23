#!/bin/bash

# ========================================
# Hive Data Warehouse Setup Script
# E-Commerce Analytics Platform
# ========================================

echo "=========================================="
echo "Setting up E-Commerce Hive Data Warehouse"
echo "=========================================="

# Set variables
WORKSPACE_DIR="/workspace"
DATA_DIR="$WORKSPACE_DIR/data"
HIVE_SCRIPTS_DIR="$WORKSPACE_DIR/hive_scripts"
HDFS_DATA_DIR="/user/hive/warehouse/ecommerce_dw.db"

# Function to print status messages
print_status() {
    echo ""
    echo ">>> $1"
    echo "----------------------------------------"
}

# Function to execute Hive commands
execute_hive() {
    local script_file=$1
    local description=$2
    
    print_status "$description"
    echo "Executing: $script_file"
    
    if hive -f "$script_file"; then
        echo "✓ SUCCESS: $description completed"
    else
        echo "✗ ERROR: Failed to execute $description"
        exit 1
    fi
}

# Check if Hive is available
print_status "Checking Hive availability"
if ! command -v hive &> /dev/null; then
    echo "✗ ERROR: Hive is not installed or not in PATH"
    echo "Please ensure Hadoop and Hive are properly installed and configured"
    exit 1
fi
echo "✓ Hive is available"

# Check if Hadoop is running
print_status "Checking Hadoop services"
if ! jps | grep -q "NameNode\|DataNode"; then
    echo "⚠ WARNING: Hadoop services may not be running"
    echo "Please start Hadoop services before proceeding"
    echo "Run: start-dfs.sh && start-yarn.sh"
fi

# Create HDFS directories if they don't exist
print_status "Setting up HDFS directories"
hdfs dfs -mkdir -p /user/hive/warehouse
hdfs dfs -mkdir -p $HDFS_DATA_DIR
echo "✓ HDFS directories created"

# Copy data files to local accessible location (if needed)
print_status "Preparing data files"
if [ -d "$DATA_DIR" ]; then
    echo "✓ Data directory exists: $DATA_DIR"
    echo "Files found:"
    ls -la "$DATA_DIR"
else
    echo "✗ ERROR: Data directory not found: $DATA_DIR"
    exit 1
fi

# Execute Hive scripts in sequence
print_status "Starting Hive warehouse setup"

# Step 1: Create tables
execute_hive "$HIVE_SCRIPTS_DIR/01_create_tables.hql" "Creating database and tables"

# Step 2: Load data
execute_hive "$HIVE_SCRIPTS_DIR/02_load_data.hql" "Loading data into tables"

# Step 3: Execute analytical queries
execute_hive "$HIVE_SCRIPTS_DIR/03_analytical_queries.hql" "Running analytical queries"

print_status "Setup completed successfully!"
echo ""
echo "=========================================="
echo "E-Commerce Hive Data Warehouse is ready!"
echo "=========================================="
echo ""
echo "Database: ecommerce_dw"
echo "Tables created:"
echo "  - customers (20 records)"
echo "  - products (20 records)"  
echo "  - orders (55 records)"
echo ""
echo "To access the warehouse:"
echo "  hive"
echo "  USE ecommerce_dw;"
echo "  SHOW TABLES;"
echo ""
echo "To run individual queries:"
echo "  hive -f hive_scripts/03_analytical_queries.hql"
echo ""
echo "=========================================="