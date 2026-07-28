with category_ranked as (
    select
        stock_item_id,
        stock_group_id,
        trim(stock_group_name) as stock_group_name,
        row_number() over (partition by stock_item_id order by stock_group_id) as rn
    from {{ source('bronze', 'product_categories') }}
),
products as (
    select
        stock_item_id,
        trim(stock_item_name) as stock_item_name,
        supplier_id,
        nullif(trim(brand), '') as brand,
        nullif(trim(size), '') as size,
        quantity_per_outer,
        unit_price,
        recommended_retail_price,
        load_date
    from {{ source('bronze', 'products') }}
    qualify row_number() over (partition by stock_item_id order by load_date desc, valid_from desc) = 1
)
select
    p.stock_item_id,
    p.stock_item_name,
    p.supplier_id,
    p.brand,
    p.size,
    p.quantity_per_outer,
    p.unit_price,
    p.recommended_retail_price,
    c.stock_group_id,
    c.stock_group_name,
    p.load_date
from products p
left join category_ranked c
  on c.stock_item_id = p.stock_item_id
 and c.rn = 1
