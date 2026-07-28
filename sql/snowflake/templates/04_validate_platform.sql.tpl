USE ROLE ACCOUNTADMIN;
USE WAREHOUSE {{SNOWFLAKE_WAREHOUSE}};

SHOW SCHEMAS IN DATABASE {{SNOWFLAKE_LAKE_DATABASE}};
SHOW ICEBERG TABLES IN DATABASE {{SNOWFLAKE_LAKE_DATABASE}};

SELECT 'bronze.products' AS table_name, COUNT(*) AS row_count FROM {{SNOWFLAKE_LAKE_DATABASE}}.bronze.products
UNION ALL SELECT 'bronze.suppliers', COUNT(*) FROM {{SNOWFLAKE_LAKE_DATABASE}}.bronze.suppliers
UNION ALL SELECT 'bronze.purchase_order_lines', COUNT(*) FROM {{SNOWFLAKE_LAKE_DATABASE}}.bronze.purchase_order_lines
UNION ALL SELECT 'bronze.invoice_lines', COUNT(*) FROM {{SNOWFLAKE_LAKE_DATABASE}}.bronze.invoice_lines
UNION ALL SELECT 'bronze.supplier_price_lists', COUNT(*) FROM {{SNOWFLAKE_LAKE_DATABASE}}.bronze.supplier_price_lists
UNION ALL SELECT 'silver.sales_with_cost', COUNT(*) FROM {{SNOWFLAKE_LAKE_DATABASE}}.silver.sales_with_cost
UNION ALL SELECT 'gold.mart_product_margin_monthly', COUNT(*) FROM {{SNOWFLAKE_LAKE_DATABASE}}.gold.mart_product_margin_monthly;

SELECT * FROM {{SNOWFLAKE_LAKE_DATABASE}}.gold.mart_product_margin_monthly
ORDER BY gross_profit DESC LIMIT 20;

SELECT * FROM {{SNOWFLAKE_LAKE_DATABASE}}.gold.mart_margin_erosion
WHERE margin_decline_flag OR high_sales_low_margin_flag
ORDER BY month_start DESC, margin_change_percentage_points ASC LIMIT 20;
