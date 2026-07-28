with silver as (
  select round(sum(net_sales), 2) as amount from {{ ref('sales_with_cost') }} where applicable_unit_cost is not null
), gold as (
  select round(sum(net_sales), 2) as amount from {{ ref('mart_product_margin_monthly') }}
)
select silver.amount as silver_amount, gold.amount as gold_amount
from silver cross join gold
where silver.amount <> gold.amount
