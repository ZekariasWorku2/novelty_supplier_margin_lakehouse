select
    date_trunc('month', invoice_date)::date as month_start,
    stock_group_id,
    coalesce(stock_group_name, 'Uncategorized') as stock_group_name,
    count(distinct stock_item_id) as product_count,
    sum(quantity) as units_sold,
    sum(net_sales) as net_sales,
    sum(estimated_cogs) as estimated_cogs,
    sum(gross_profit) as gross_profit,
    case when sum(net_sales) = 0 then null else sum(gross_profit) / sum(net_sales) * 100 end as gross_margin_percentage,
    max(load_date) as load_date
from {{ ref('sales_with_cost') }}
where applicable_unit_cost is not null
group by 1,2,3
