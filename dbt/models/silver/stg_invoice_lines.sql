select
    invoice_line_id,
    invoice_id,
    invoice_date,
    stock_item_id,
    quantity,
    unit_price,
    tax_rate,
    tax_amount,
    line_profit,
    extended_price,
    load_date
from {{ source('bronze', 'invoice_lines') }}
where quantity <> 0
  and unit_price is not null
  and stock_item_id is not null
qualify row_number() over (
    partition by invoice_line_id
    order by load_date desc, last_edited_when desc
) = 1
