with monthly as (
    select
        date_trunc('month', invoice_date)::date as month_start,
        stock_item_id,
        stock_item_name,
        supplier_id,
        stock_group_id,
        stock_group_name,
        sum(quantity) as units_sold,
        sum(net_sales) as net_sales,
        sum(estimated_cogs) as estimated_cogs,
        sum(gross_profit) as gross_profit,
        case when sum(net_sales) = 0 then null else sum(gross_profit) / sum(net_sales) * 100 end as gross_margin_percentage,
        max(load_date) as load_date
    from {{ ref('sales_with_cost') }}
    where applicable_unit_cost is not null
    group by 1,2,3,4,5,6
), with_previous as (
    select
        *,
        lag(gross_margin_percentage) over (partition by stock_item_id order by month_start) as previous_month_margin_percentage
    from monthly
)
select
    *,
    gross_margin_percentage - previous_month_margin_percentage as margin_change_percentage_points
from with_previous
