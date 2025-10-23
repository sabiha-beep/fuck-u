#!/usr/bin/env bash
set -euo pipefail

# Usage: ./scripts/run_hive.sh [HDFS_DATA_DIR] [LOCAL_DATA_DIR]
# Example local run inside Hadoop VM:
#   ./scripts/run_hive.sh /user/$USER/retail_dw /home/$USER/hive_dw/data

HDFS_DATA_DIR=${1:-/user/$USER/retail_dw}
LOCAL_DATA_DIR=${2:-$(cd "$(dirname "$0")/../data" && pwd)}

echo "HDFS target: $HDFS_DATA_DIR"
echo "Local data : $LOCAL_DATA_DIR"

hive \
  -hivevar data_dir=$HDFS_DATA_DIR \
  -hivevar data_dir_hdfs=$HDFS_DATA_DIR \
  -hivevar data_dir_local=$LOCAL_DATA_DIR \
  -f "$(cd "$(dirname "$0")/../hql" && pwd)/01_ddl.sql"

echo "Loading data..."
hive \
  -hivevar data_dir=$HDFS_DATA_DIR \
  -hivevar data_dir_hdfs=$HDFS_DATA_DIR \
  -hivevar data_dir_local=$LOCAL_DATA_DIR \
  -f "$(cd "$(dirname "$0")/../hql" && pwd)/02_load.sql"

echo "Running queries..."
hive \
  -hivevar data_dir=$HDFS_DATA_DIR \
  -hivevar data_dir_hdfs=$HDFS_DATA_DIR \
  -hivevar data_dir_local=$LOCAL_DATA_DIR \
  -f "$(cd "$(dirname "$0")/../hql" && pwd)/03_queries.sql" | tee "$(cd "$(dirname "$0")/.." && pwd)/outputs/query_results.txt"

echo "Done. Results saved to outputs/query_results.txt"
