with cost_monthly as (
    select
        date_trunc('month', effective_date)::date as month_start,
        supplier_id,
        avg(unit_cost) as average_unit_cost,
        count(*) as purchase_line_count,
        count(distinct stock_item_id) as products_supplied
    from {{ ref('supplier_cost_history') }}
    group by 1,2
), cost_with_previous as (
    select
        *,
        lag(average_unit_cost) over (partition by supplier_id order by month_start) as previous_month_average_unit_cost
    from cost_monthly
), sales_monthly as (
    select
        date_trunc('month', invoice_date)::date as month_start,
        supplier_id,
        sum(quantity) as units_sold,
        sum(net_sales) as net_sales,
        sum(estimated_cogs) as estimated_cogs,
        sum(gross_profit) as gross_profit,
        max(load_date) as load_date
    from {{ ref('sales_with_cost') }}
    group by 1,2
)
select
    c.month_start,
    c.supplier_id,
    s.supplier_name,
    c.average_unit_cost,
    c.previous_month_average_unit_cost,
    case when c.previous_month_average_unit_cost = 0 then null
         else (c.average_unit_cost - c.previous_month_average_unit_cost) / c.previous_month_average_unit_cost * 100 end as cost_change_percentage,
    c.purchase_line_count,
    c.products_supplied,
    coalesce(m.units_sold, 0) as units_sold,
    coalesce(m.net_sales, 0) as net_sales,
    coalesce(m.estimated_cogs, 0) as estimated_cogs,
    coalesce(m.gross_profit, 0) as gross_profit,
    coalesce(m.load_date, current_date()) as load_date
from cost_with_previous c
join {{ ref('stg_suppliers') }} s on s.supplier_id = c.supplier_id
left join sales_monthly m on m.supplier_id = c.supplier_id and m.month_start = c.month_start
