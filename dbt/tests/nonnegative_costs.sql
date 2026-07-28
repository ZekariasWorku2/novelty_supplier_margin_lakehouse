select *
from {{ ref('supplier_cost_history') }}
where unit_cost < 0
