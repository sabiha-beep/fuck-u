## Hive Warehouse Design: Retail Analytics (Customers, Products, Orders)

This project implements a Hive-based data warehouse on a synthetic retail dataset. It contains four external tables with 549+ records in total: `customers` (30), `products` (40), `orders` (120), and `order_items` (359). Scripts are provided to generate CSVs, create tables, load data into HDFS, and execute eight analytical queries.

### a) Table design (star schema)
- **customers**: customer profile and signup date for geo/customer analyses.
- **products**: catalog with category, brand, price, and active flag.
- **orders** (fact header): order-level attributes: dates, status, payment method, destination, and `total_amount`.
- **order_items** (fact lines): line-level detail including quantity, unit price, discount, and line total. This enables category/product granularity and discount analytics.

Design choices: external tables enable simple reloads; CSV with OpenCSVSerde for straightforward ingestion; numeric amounts use DECIMAL for precision. The schema balances normalization (separate dimensions) with analytics convenience (`total_amount` stored for headers and recomputable via items).

### b) Building tables (evidence and steps)
1) Generate CSVs on the VM:
```bash
python3 scripts/generate_data.py
```
2) Create database and external tables, parameterized by HDFS data dir:
```bash
hive -hivevar data_dir=/user/$USER/retail_dw -f hql/01_ddl.sql
```
3) Load data and set locations (HDFS + local CSV uploads):
```bash
hive -hivevar data_dir_hdfs=/user/$USER/retail_dw \
     -hivevar data_dir_local=$(pwd)/data \
     -f hql/02_load.sql
```
Evidence to capture in screenshots:
- Hive CLI showing `CREATE DATABASE` and `CREATE EXTERNAL TABLE` execution.
- HDFS directory tree with CSV files: `hdfs dfs -ls -R /user/$USER/retail_dw`.
- `DESCRIBE FORMATTED retail_dw.orders;` confirming SerDe and location.

### c) Populating tables
CSV content is uploaded to HDFS with `DFS -put` and the table locations are pointed to those folders. Because tables are external and use OpenCSVSerde with headers, they will read the CSV data files directly. After loading:
- Validate counts: `SELECT count(*) FROM orders;`, `... FROM order_items;` etc.
- Basic integrity checks: inner joins between `orders` and `customers`, referential coverage between `order_items` and `products`.
Screenshots to include: the `SELECT count(*)` results and a sample `SELECT * FROM customers LIMIT 5;`.

### d) Query design (8 queries)
The `hql/03_queries.sql` file contains the following:
- **Monthly revenue** grouped by `yyyy-MM`, filtering to shipped/delivered orders.
- **Top 5 customers by spend** using group-by and order-by with limit.
- **Category performance** combining `order_items` and `products` with CTEs, computing discount rate.
- **Payment conversion** comparing delivered share by payment method.
- **RFM-like recency/monetary bucketing** with `datediff` and CASE expression.
- **Product affinity** (co-ordered pairs) via self-join on `order_items`, de-duplicated using `<` inequality.
- **Geo revenue breakdown** by country/state/city.
- **Active vs inactive products revenue split** via CASE grouping.
Capture screenshots of the Hive CLI executing each query and showing results. For large outputs, include the first screen and the final row count where relevant.

### How to run end-to-end
```bash
# from project root
./scripts/run_hive.sh /user/$USER/retail_dw $(pwd)/data
```
This script executes DDL, loads files to HDFS, and runs the 8 queries, saving results to `outputs/query_results.txt`.

### Notes for screenshots (must prove Hive on your Hadoop VM)
- Include hostname prompt that matches your VM.
- Show Hive version: `hive --version`.
- Show HDFS operations: `hdfs dfs -ls -R /user/$USER/retail_dw`.
- Show `USE retail_dw;` and `SELECT current_database();` output.
- Include at least one `EXPLAIN` plan (e.g., Query 1) screenshot to demonstrate Hive execution.

### Brief discussion
This warehouse models a common retail star schema enabling multi-dimensional analysis: time, customer, product, and geography. External tables over CSVs make ingestion and re-generation easy; in a production setting, ORC/Parquet with partitions (e.g., by `order_date` month or `shipping_country`) would improve performance and compression. The eight queries demonstrate aggregation, ranking, CTEs, conditional logic, self-joins, and dimensional rollups typical in analytics. The dataset size is modest for demonstration but structurally reflects realistic warehouse workloads, ensuring correctness and clarity while showcasing a variety of analytical patterns.
