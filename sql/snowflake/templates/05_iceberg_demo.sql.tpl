USE ROLE ACCOUNTADMIN;
USE WAREHOUSE {{SNOWFLAKE_WAREHOUSE}};
USE DATABASE {{SNOWFLAKE_LAKE_DATABASE}};

-- Capture current state before a controlled cost correction.
SELECT CURRENT_TIMESTAMP() AS before_change_timestamp;
SELECT * FROM TABLE({{SNOWFLAKE_LAKE_DATABASE}}.INFORMATION_SCHEMA.ICEBERG_TABLE_FILES(
  TABLE_NAME => '{{SNOWFLAKE_LAKE_DATABASE}}.BRONZE.SUPPLIER_PRICE_LISTS'
));

-- Controlled 2% correction for a single supplier/product row.
UPDATE {{SNOWFLAKE_LAKE_DATABASE}}.bronze.supplier_price_lists
SET unit_cost = unit_cost * 1.02,
    load_date = CURRENT_DATE()
WHERE (supplier_id, stock_item_id, effective_date) = (
  SELECT supplier_id, stock_item_id, effective_date
  FROM {{SNOWFLAKE_LAKE_DATABASE}}.bronze.supplier_price_lists
  ORDER BY supplier_id, stock_item_id, effective_date
  LIMIT 1
);

-- Rerun dbt and publish after this SQL to propagate the correction.
-- Snowflake Time Travel retention for externally managed Iceberg tables is controlled by Iceberg metadata.
-- Use the timestamp returned above in a query such as:
-- SELECT * FROM <table> AT(TIMESTAMP => '<timestamp>'::TIMESTAMP_LTZ);
