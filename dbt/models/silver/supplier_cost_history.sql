with purchase_costs as (
    select
        supplier_id,
        stock_item_id,
        order_date as effective_date,
        expected_unit_cost as unit_cost,
        'PURCHASE_ORDER' as source_type,
        1 as source_priority,
        load_date
    from {{ ref('stg_purchase_order_lines') }}
),
price_list_costs as (
    select
        supplier_id,
        stock_item_id,
        effective_date,
        unit_cost * (1 - coalesce(discount_percentage, 0) / 100) as unit_cost,
        'SUPPLIER_PRICE_LIST' as source_type,
        2 as source_priority,
        load_date
    from {{ source('bronze', 'supplier_price_lists') }}
    where unit_cost >= 0
),
combined as (
    select * from purchase_costs
    union all
    select * from price_list_costs
),
deduplicated_costs as (
    select
        supplier_id,
        stock_item_id,
        effective_date,
        unit_cost,
        source_type,
        source_priority,
        load_date
    from combined
    qualify row_number() over (
        partition by supplier_id, stock_item_id, effective_date
        order by source_priority desc, load_date desc
    ) = 1
),
opening_costs as (
    select
        supplier_id,
        stock_item_id,
        to_date('1900-01-01') as effective_date,
        unit_cost,
        'OPENING_BACKFILL' as source_type,
        0 as source_priority,
        load_date
    from deduplicated_costs
    qualify row_number() over (
        partition by supplier_id, stock_item_id
        order by effective_date, source_priority desc, load_date desc
    ) = 1
)
select * from deduplicated_costs
union all
select * from opening_costs
