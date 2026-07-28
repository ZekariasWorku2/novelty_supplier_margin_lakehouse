select
    supplier_id,
    trim(supplier_name) as supplier_name,
    supplier_category_id,
    nullif(trim(supplier_reference), '') as supplier_reference,
    payment_days,
    load_date
from {{ source('bronze', 'suppliers') }}
qualify row_number() over (partition by supplier_id order by load_date desc, valid_from desc) = 1
