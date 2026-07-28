{% macro publish_one(target_schema, target_table, work_schema, work_view) %}
  {% set lake_db = env_var('SNOWFLAKE_LAKE_DATABASE') %}
  {% set work_db = env_var('SNOWFLAKE_WORK_DATABASE') %}
  {% set truncate_sql %}truncate table {{ lake_db }}.{{ target_schema }}.{{ target_table }}{% endset %}
  {% set insert_sql %}
    insert into {{ lake_db }}.{{ target_schema }}.{{ target_table }}
    select * from {{ work_db }}.{{ work_schema }}.{{ work_view }}
  {% endset %}
  {% do log('Publishing ' ~ work_schema ~ '.' ~ work_view ~ ' -> ' ~ target_schema ~ '.' ~ target_table, info=True) %}
  {% do run_query(truncate_sql) %}
  {% do run_query(insert_sql) %}
{% endmacro %}

{% macro publish_all() %}
  {{ publish_one('silver', 'products_clean', 'SILVER_WORK', 'STG_PRODUCTS') }}
  {{ publish_one('silver', 'suppliers_clean', 'SILVER_WORK', 'STG_SUPPLIERS') }}
  {{ publish_one('silver', 'supplier_cost_history', 'SILVER_WORK', 'SUPPLIER_COST_HISTORY') }}
  {{ publish_one('silver', 'sales_with_cost', 'SILVER_WORK', 'SALES_WITH_COST') }}
  {{ publish_one('gold', 'mart_product_margin_monthly', 'GOLD_WORK', 'MART_PRODUCT_MARGIN_MONTHLY') }}
  {{ publish_one('gold', 'mart_supplier_cost_performance', 'GOLD_WORK', 'MART_SUPPLIER_COST_PERFORMANCE') }}
  {{ publish_one('gold', 'mart_margin_erosion', 'GOLD_WORK', 'MART_MARGIN_EROSION') }}
  {{ publish_one('gold', 'mart_category_profitability', 'GOLD_WORK', 'MART_CATEGORY_PROFITABILITY') }}
{% endmacro %}
