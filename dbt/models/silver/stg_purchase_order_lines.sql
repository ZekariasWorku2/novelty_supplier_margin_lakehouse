select
    purchase_order_line_id,
    purchase_order_id,
    supplier_id,
    stock_item_id,
    order_date,
    ordered_outers,
    received_outers,
    expected_unit_price_per_outer,
    quantity_per_outer,
    expected_unit_cost,
    last_receipt_date,
    is_order_line_finalized,
    load_date
from {{ source('bronze', 'purchase_order_lines') }}
where expected_unit_cost is not null
  and expected_unit_cost >= 0
  and stock_item_id is not null
  and supplier_id is not null
qualify row_number() over (
    partition by purchase_order_line_id
    order by load_date desc, last_edited_when desc
) = 1
