## Hive Warehouse Project

This project implements a small e-commerce data warehouse on Hive with synthetic data. It includes scripts to generate data, ingest it to HDFS, create raw external tables, create managed DW tables, load data, and run 8 analytical queries.

### Prerequisites
- Hadoop + HDFS running
- Hive (hive or beeline)
- HDFS access (`hdfs dfs` available)

### Directory Structure
- `data/`: CSV files (no header)
- `scripts/`: helper scripts
- `hive/ddl/`: database and table DDL
- `hive/dml/`: load transformations from raw to DW
- `hive/queries/`: analytical queries
- `results/`: capture screenshots/outputs here

### Steps
1. Generate data
```bash
python3 scripts/generate_data.py
```

2. Ingest CSVs to HDFS
```bash
bash scripts/ingest_to_hdfs.sh
```
This places files under HDFS paths:
- `/data/raw/customers/`
- `/data/raw/products/`
- `/data/raw/orders/`
- `/data/raw/order_items/`

3. Create databases and tables in Hive
Run in `hive` shell or `beeline`:
```sql
-- Databases
SOURCE hive/ddl/01_databases.hql;

-- Raw external tables
SOURCE hive/ddl/02_raw_tables.hql;

-- DW managed tables
SOURCE hive/ddl/03_dw_tables.hql;
```

4. Load data into DW
```sql
SOURCE hive/dml/01_load_dw.hql;
```

5. Run analytical queries
```sql
SOURCE hive/queries/queries.hql;
```

### Screenshots to capture (save under `results/`)
- Hive shell showing version and `SHOW DATABASES;`
- `hdfs dfs -ls -R /data/raw` output
- `DESCRIBE FORMATTED` for one raw table and one DW table
- `SELECT * FROM raw_db.raw_customers LIMIT 10;`
- `SELECT * FROM dw_db.dim_customers LIMIT 10;`
- Query results for all 8 queries

