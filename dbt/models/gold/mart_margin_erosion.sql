with ranked as (
    select
        *,
        percentile_cont(0.75) within group (order by units_sold) over (partition by month_start) as high_sales_threshold,
        row_number() over (partition by stock_item_id order by month_start desc) as recency_rank
    from {{ ref('mart_product_margin_monthly') }}
)
select
    month_start,
    stock_item_id,
    stock_item_name,
    supplier_id,
    units_sold,
    net_sales,
    gross_profit,
    gross_margin_percentage,
    previous_month_margin_percentage,
    margin_change_percentage_points,
    (units_sold >= high_sales_threshold and gross_margin_percentage < 20) as high_sales_low_margin_flag,
    (margin_change_percentage_points < 0) as margin_decline_flag,
    (margin_change_percentage_points < 0
      and lag(margin_change_percentage_points) over (partition by stock_item_id order by month_start) < 0) as consecutive_margin_deterioration_flag,
    load_date
from ranked
