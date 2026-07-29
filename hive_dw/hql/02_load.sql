-- Load CSVs into external table locations
-- Assumes HDFS paths are provided via hivevar:data_dir_hdfs

USE retail_dw;

-- Create directories on HDFS (if not exist)
DFS -mkdir -p ${hivevar:data_dir_hdfs}/customers;
DFS -mkdir -p ${hivevar:data_dir_hdfs}/products;
DFS -mkdir -p ${hivevar:data_dir_hdfs}/orders;
DFS -mkdir -p ${hivevar:data_dir_hdfs}/order_items;

-- Put local CSVs to HDFS
DFS -put -f ${hivevar:data_dir_local}/customers.csv ${hivevar:data_dir_hdfs}/customers/;
DFS -put -f ${hivevar:data_dir_local}/products.csv ${hivevar:data_dir_hdfs}/products/;
DFS -put -f ${hivevar:data_dir_local}/orders.csv ${hivevar:data_dir_hdfs}/orders/;
DFS -put -f ${hivevar:data_dir_local}/order_items.csv ${hivevar:data_dir_hdfs}/order_items/;

-- Point external tables to HDFS directories
ALTER TABLE customers SET LOCATION '${hivevar:data_dir_hdfs}/customers';
ALTER TABLE products SET LOCATION '${hivevar:data_dir_hdfs}/products';
ALTER TABLE orders SET LOCATION '${hivevar:data_dir_hdfs}/orders';
ALTER TABLE order_items SET LOCATION '${hivevar:data_dir_hdfs}/order_items';
