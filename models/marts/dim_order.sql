select
    order_id,
    order_status
from {{ ref('stg_orders') }}
