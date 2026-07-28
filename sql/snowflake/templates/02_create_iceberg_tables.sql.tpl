USE ROLE ACCOUNTADMIN;
USE WAREHOUSE {{SNOWFLAKE_WAREHOUSE}};
USE DATABASE {{SNOWFLAKE_LAKE_DATABASE}};

USE SCHEMA bronze;
CREATE ICEBERG TABLE IF NOT EXISTS products (
  stock_item_id NUMBER(38,0), stock_item_name STRING, supplier_id NUMBER(38,0), brand STRING, size STRING,
  quantity_per_outer NUMBER(38,0), unit_price NUMBER(18,2), recommended_retail_price NUMBER(18,2),
  tax_rate NUMBER(10,3), lead_time_days NUMBER(38,0), is_chiller_stock BOOLEAN,
  valid_from TIMESTAMP_NTZ, valid_to TIMESTAMP_NTZ,
  load_date DATE, batch_id STRING, source_system STRING, source_file STRING
) BASE_LOCATION = 's3://{{S3_BUCKET}}/iceberg/bronze/products' TARGET_FILE_SIZE = '64MB';

CREATE ICEBERG TABLE IF NOT EXISTS product_categories (
  stock_item_id NUMBER(38,0), stock_group_id NUMBER(38,0), stock_group_name STRING,
  load_date DATE, batch_id STRING, source_system STRING, source_file STRING
) BASE_LOCATION = 's3://{{S3_BUCKET}}/iceberg/bronze/product_categories' TARGET_FILE_SIZE = '64MB';

CREATE ICEBERG TABLE IF NOT EXISTS suppliers (
  supplier_id NUMBER(38,0), supplier_name STRING, supplier_category_id NUMBER(38,0), supplier_reference STRING,
  payment_days NUMBER(38,0), valid_from TIMESTAMP_NTZ, valid_to TIMESTAMP_NTZ,
  load_date DATE, batch_id STRING, source_system STRING, source_file STRING
) BASE_LOCATION = 's3://{{S3_BUCKET}}/iceberg/bronze/suppliers' TARGET_FILE_SIZE = '64MB';

CREATE ICEBERG TABLE IF NOT EXISTS purchase_orders (
  purchase_order_id NUMBER(38,0), supplier_id NUMBER(38,0), order_date DATE, expected_delivery_date DATE,
  is_order_finalized BOOLEAN, last_edited_when TIMESTAMP_NTZ,
  load_date DATE, batch_id STRING, source_system STRING, source_file STRING
) BASE_LOCATION = 's3://{{S3_BUCKET}}/iceberg/bronze/purchase_orders' PARTITION BY (YEAR(order_date)) TARGET_FILE_SIZE = '64MB';

CREATE ICEBERG TABLE IF NOT EXISTS purchase_order_lines (
  purchase_order_line_id NUMBER(38,0), purchase_order_id NUMBER(38,0), supplier_id NUMBER(38,0), stock_item_id NUMBER(38,0),
  order_date DATE, ordered_outers NUMBER(38,0), received_outers NUMBER(38,0),
  expected_unit_price_per_outer NUMBER(18,4), quantity_per_outer NUMBER(38,0),
  expected_unit_cost NUMBER(18,4), last_receipt_date DATE, is_order_line_finalized BOOLEAN,
  last_edited_when TIMESTAMP_NTZ,
  load_date DATE, batch_id STRING, source_system STRING, source_file STRING
) BASE_LOCATION = 's3://{{S3_BUCKET}}/iceberg/bronze/purchase_order_lines' PARTITION BY (YEAR(order_date)) TARGET_FILE_SIZE = '64MB';

CREATE ICEBERG TABLE IF NOT EXISTS invoices (
  invoice_id NUMBER(38,0), customer_id NUMBER(38,0), bill_to_customer_id NUMBER(38,0), order_id NUMBER(38,0),
  invoice_date DATE, is_credit_note BOOLEAN, last_edited_when TIMESTAMP_NTZ,
  load_date DATE, batch_id STRING, source_system STRING, source_file STRING
) BASE_LOCATION = 's3://{{S3_BUCKET}}/iceberg/bronze/invoices' PARTITION BY (YEAR(invoice_date)) TARGET_FILE_SIZE = '64MB';

CREATE ICEBERG TABLE IF NOT EXISTS invoice_lines (
  invoice_line_id NUMBER(38,0), invoice_id NUMBER(38,0), invoice_date DATE, stock_item_id NUMBER(38,0),
  quantity NUMBER(38,0), unit_price NUMBER(18,2), tax_rate NUMBER(10,3), tax_amount NUMBER(18,2),
  line_profit NUMBER(18,2), extended_price NUMBER(18,2), last_edited_when TIMESTAMP_NTZ,
  load_date DATE, batch_id STRING, source_system STRING, source_file STRING
) BASE_LOCATION = 's3://{{S3_BUCKET}}/iceberg/bronze/invoice_lines' PARTITION BY (MONTH(invoice_date)) TARGET_FILE_SIZE = '64MB';

CREATE ICEBERG TABLE IF NOT EXISTS supplier_price_lists (
  supplier_id NUMBER(38,0), stock_item_id NUMBER(38,0), unit_cost NUMBER(18,4), effective_date DATE,
  discount_percentage NUMBER(9,4), currency_code STRING, file_date DATE,
  load_date DATE, batch_id STRING, source_system STRING, source_file STRING
) BASE_LOCATION = 's3://{{S3_BUCKET}}/iceberg/bronze/supplier_price_lists' PARTITION BY (YEAR(effective_date)) TARGET_FILE_SIZE = '64MB';

USE SCHEMA silver;
CREATE ICEBERG TABLE IF NOT EXISTS products_clean (
  stock_item_id NUMBER(38,0), stock_item_name STRING, supplier_id NUMBER(38,0), brand STRING, size STRING,
  quantity_per_outer NUMBER(38,0), unit_price NUMBER(18,2), recommended_retail_price NUMBER(18,2),
  stock_group_id NUMBER(38,0), stock_group_name STRING, load_date DATE
) BASE_LOCATION = 's3://{{S3_BUCKET}}/iceberg/silver/products_clean' TARGET_FILE_SIZE = '64MB';

CREATE ICEBERG TABLE IF NOT EXISTS suppliers_clean (
  supplier_id NUMBER(38,0), supplier_name STRING, supplier_category_id NUMBER(38,0),
  supplier_reference STRING, payment_days NUMBER(38,0), load_date DATE
) BASE_LOCATION = 's3://{{S3_BUCKET}}/iceberg/silver/suppliers_clean' TARGET_FILE_SIZE = '64MB';

CREATE ICEBERG TABLE IF NOT EXISTS supplier_cost_history (
  supplier_id NUMBER(38,0), stock_item_id NUMBER(38,0), effective_date DATE, unit_cost NUMBER(18,4),
  source_type STRING, source_priority NUMBER(38,0), load_date DATE
) BASE_LOCATION = 's3://{{S3_BUCKET}}/iceberg/silver/supplier_cost_history' PARTITION BY (YEAR(effective_date)) TARGET_FILE_SIZE = '64MB';

CREATE ICEBERG TABLE IF NOT EXISTS sales_with_cost (
  invoice_line_id NUMBER(38,0), invoice_id NUMBER(38,0), invoice_date DATE, stock_item_id NUMBER(38,0),
  supplier_id NUMBER(38,0), stock_item_name STRING, stock_group_id NUMBER(38,0), stock_group_name STRING,
  quantity NUMBER(38,0), unit_price NUMBER(18,2), net_sales NUMBER(18,2),
  applicable_unit_cost NUMBER(18,4), estimated_cogs NUMBER(18,2), gross_profit NUMBER(18,2),
  gross_margin_percentage NUMBER(18,4), cost_effective_date DATE, load_date DATE
) BASE_LOCATION = 's3://{{S3_BUCKET}}/iceberg/silver/sales_with_cost' PARTITION BY (MONTH(invoice_date)) TARGET_FILE_SIZE = '64MB';

USE SCHEMA gold;
CREATE ICEBERG TABLE IF NOT EXISTS mart_product_margin_monthly (
  month_start DATE, stock_item_id NUMBER(38,0), stock_item_name STRING, supplier_id NUMBER(38,0),
  stock_group_id NUMBER(38,0), stock_group_name STRING, units_sold NUMBER(38,0),
  net_sales NUMBER(18,2), estimated_cogs NUMBER(18,2), gross_profit NUMBER(18,2),
  gross_margin_percentage NUMBER(18,4), previous_month_margin_percentage NUMBER(18,4),
  margin_change_percentage_points NUMBER(18,4), load_date DATE
) BASE_LOCATION = 's3://{{S3_BUCKET}}/iceberg/gold/mart_product_margin_monthly' PARTITION BY (YEAR(month_start)) TARGET_FILE_SIZE = '64MB';

CREATE ICEBERG TABLE IF NOT EXISTS mart_supplier_cost_performance (
  month_start DATE, supplier_id NUMBER(38,0), supplier_name STRING, average_unit_cost NUMBER(18,4),
  previous_month_average_unit_cost NUMBER(18,4), cost_change_percentage NUMBER(18,4),
  purchase_line_count NUMBER(38,0), products_supplied NUMBER(38,0), units_sold NUMBER(38,0),
  net_sales NUMBER(18,2), estimated_cogs NUMBER(18,2), gross_profit NUMBER(18,2), load_date DATE
) BASE_LOCATION = 's3://{{S3_BUCKET}}/iceberg/gold/mart_supplier_cost_performance' PARTITION BY (YEAR(month_start)) TARGET_FILE_SIZE = '64MB';

CREATE ICEBERG TABLE IF NOT EXISTS mart_margin_erosion (
  month_start DATE, stock_item_id NUMBER(38,0), stock_item_name STRING, supplier_id NUMBER(38,0),
  units_sold NUMBER(38,0), net_sales NUMBER(18,2), gross_profit NUMBER(18,2),
  gross_margin_percentage NUMBER(18,4), previous_month_margin_percentage NUMBER(18,4),
  margin_change_percentage_points NUMBER(18,4), high_sales_low_margin_flag BOOLEAN,
  margin_decline_flag BOOLEAN, consecutive_margin_deterioration_flag BOOLEAN, load_date DATE
) BASE_LOCATION = 's3://{{S3_BUCKET}}/iceberg/gold/mart_margin_erosion' PARTITION BY (YEAR(month_start)) TARGET_FILE_SIZE = '64MB';

CREATE ICEBERG TABLE IF NOT EXISTS mart_category_profitability (
  month_start DATE, stock_group_id NUMBER(38,0), stock_group_name STRING, product_count NUMBER(38,0),
  units_sold NUMBER(38,0), net_sales NUMBER(18,2), estimated_cogs NUMBER(18,2),
  gross_profit NUMBER(18,2), gross_margin_percentage NUMBER(18,4), load_date DATE
) BASE_LOCATION = 's3://{{S3_BUCKET}}/iceberg/gold/mart_category_profitability' PARTITION BY (YEAR(month_start)) TARGET_FILE_SIZE = '64MB';
