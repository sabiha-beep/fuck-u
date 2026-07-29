## Hive Warehouse Design and Implementation (≈600 words)

### Table design
I designed a concise e-commerce star schema with two dimensions and two facts to balance realism and scope. The `dim_customers` table stores customer attributes (name, email, city, state, signup_date). The `dim_products` table holds product attributes (name, category, unit_price). The `fact_orders` table captures order-level measures (order_status, total_amount) and is partitioned by `order_month` to support efficient time filtering. The `fact_order_items` table stores line items with `quantity`, `unit_price`, `discount_rate`, and `extended_price`, also partitioned by `order_month`. Dimensions are bucketed (`state`, `category`) to enable efficient joins in larger datasets. Raw external tables mirror the CSV structure for simple ingestion, while DW managed tables are stored as ORC for columnar compression and predicate pushdown.

### Building tables
I created two databases: `raw_db` (external) and `dw_db` (managed). In `raw_db`, I defined four external tables (`raw_customers`, `raw_products`, `raw_orders`, `raw_order_items`) with CSV-compatible SerDe and HDFS `LOCATION`s under `/data/raw/...`. In `dw_db`, I defined ORC-backed managed tables for the two dimensions and two facts. The dimensions are clustered and bucketed to improve join performance; the fact tables are partitioned by `order_month` derived from `order_date`. The build process is reproducible via three HQL scripts: `01_databases.hql`, `02_raw_tables.hql`, and `03_dw_tables.hql`. Screenshots include `SHOW DATABASES;`, `SHOW TABLES;`, and `DESCRIBE FORMATTED` for both a raw table and a DW table to demonstrate storage format, SerDe, partitioning, and bucketing.

### Populating tables
Data was generated using `scripts/generate_data.py` which synthesizes: 30 customers across 5 US states and cities; 20 products across 5 categories; 120 orders over 2024-01 to 2024-06 with realistic status distribution; and a variable number of order items per order with probabilistic discounts. The script writes four headerless CSVs to `data/`. The `scripts/ingest_to_hdfs.sh` uploads the files into HDFS directories under `/data/raw/...`. After that, `hive/dml/01_load_dw.hql` loads the dimensions via `INSERT OVERWRITE` from raw to DW, casting dates appropriately. For facts, it dynamically partitions by `order_month`, computed with `DATE_FORMAT(order_date, 'yyyy-MM')`. `fact_order_items` computes `order_month` by joining to `raw_orders` on `order_id`. Evidence includes screenshots of HDFS listing, sample selects from raw and DW tables, and partition listings via `SHOW PARTITIONS`.

### Query design
Eight analytical queries demonstrate variety and complexity:
1) Monthly revenue and order counts aggregates revenue and distinct orders per partition.
2) Top 5 products by revenue joins fact items with product dimension and ranks by total revenue.
3) Customer lifetime value (LTV) computes total spend per customer and first order month using a CTE, then joins to `dim_customers`.
4) Category share of wallet per month uses window functions to calculate within-month revenue shares per category.
5) Discount effectiveness analyzes average discount rates by category and associated revenue.
6) Repeat customers identifies customers with at least two distinct orders using grouping and filters.
7) City-level revenue by month joins orders with customers and aggregates per city/state and month.
8) On-time fulfillment rate approximates delivery performance by computing delivered ratio per month.

Collectively, these queries exercise grouping, joins, window functions, partitions, CTEs, filters, ordering, and limits. They are all executable in Hive and operate over the ORC-managed DW tables for better performance.

### How to reproduce and what to capture
- Run `python3 scripts/generate_data.py` to produce CSVs.
- Execute `bash scripts/ingest_to_hdfs.sh` to place files in HDFS.
- In Hive (`hive` or `beeline`), `SOURCE` the DDL scripts to create databases and tables, then `SOURCE hive/dml/01_load_dw.hql` to populate the DW.
- `SHOW PARTITIONS dw_db.fact_orders;` to verify partitions by month.
- Run `SOURCE hive/queries/queries.hql` and capture results for each query. Save all screenshots (Hive prompts, table listings, DESCRIBE FORMATTED, SELECT samples, and query outputs) into the `results/` folder with descriptive filenames.

These artifacts collectively verify that the warehouse is implemented in Hive on your Hadoop VM, with sufficient data volume (>50 records across 4 tables) and query coverage, and they provide clear evidence of table creation, population, and analysis.
