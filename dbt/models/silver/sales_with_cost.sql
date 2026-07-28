with sales as (
    select
        il.invoice_line_id,
        il.invoice_id,
        il.invoice_date,
        il.stock_item_id,
        p.supplier_id,
        p.stock_item_name,
        p.stock_group_id,
        p.stock_group_name,
        il.quantity,
        il.unit_price,
        il.quantity * il.unit_price as net_sales,
        il.load_date
    from {{ ref('stg_invoice_lines') }} il
    join {{ ref('stg_products') }} p
      on p.stock_item_id = il.stock_item_id
),
matched as (
    select
        s.*,
        c.unit_cost as applicable_unit_cost,
        c.effective_date as cost_effective_date,
        row_number() over (
            partition by s.invoice_line_id
            order by c.effective_date desc, c.source_priority desc, c.load_date desc
        ) as cost_rank
    from sales s
    left join {{ ref('supplier_cost_history') }} c
      on c.supplier_id = s.supplier_id
     and c.stock_item_id = s.stock_item_id
     and c.effective_date <= s.invoice_date
)
select
    invoice_line_id,
    invoice_id,
    invoice_date,
    stock_item_id,
    supplier_id,
    stock_item_name,
    stock_group_id,
    stock_group_name,
    quantity,
    unit_price,
    net_sales,
    applicable_unit_cost,
    quantity * applicable_unit_cost as estimated_cogs,
    net_sales - (quantity * applicable_unit_cost) as gross_profit,
    case when net_sales = 0 then null
         else ((net_sales - (quantity * applicable_unit_cost)) / net_sales) * 100 end as gross_margin_percentage,
    cost_effective_date,
    load_date
from matched
where cost_rank = 1
