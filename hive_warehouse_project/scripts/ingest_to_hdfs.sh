#!/usr/bin/env bash
set -euo pipefail

# Paths in HDFS
RAW_BASE="/data/raw"

hdfs dfs -mkdir -p ${RAW_BASE}/customers
hdfs dfs -mkdir -p ${RAW_BASE}/products
hdfs dfs -mkdir -p ${RAW_BASE}/orders
hdfs dfs -mkdir -p ${RAW_BASE}/order_items

# Put CSVs (overwrite by first removing if exist)
hdfs dfs -rm -f ${RAW_BASE}/customers/* || true
hdfs dfs -rm -f ${RAW_BASE}/products/* || true
hdfs dfs -rm -f ${RAW_BASE}/orders/* || true
hdfs dfs -rm -f ${RAW_BASE}/order_items/* || true

hdfs dfs -put -f "$(dirname "$0")/../data/customers.csv" ${RAW_BASE}/customers/
hdfs dfs -put -f "$(dirname "$0")/../data/products.csv" ${RAW_BASE}/products/
hdfs dfs -put -f "$(dirname "$0")/../data/orders.csv" ${RAW_BASE}/orders/
hdfs dfs -put -f "$(dirname "$0")/../data/order_items.csv" ${RAW_BASE}/order_items/

echo "HDFS ingest complete under ${RAW_BASE}"