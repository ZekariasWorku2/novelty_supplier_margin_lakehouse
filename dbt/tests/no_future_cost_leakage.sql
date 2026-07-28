select *
from {{ ref('sales_with_cost') }}
where cost_effective_date > invoice_date
