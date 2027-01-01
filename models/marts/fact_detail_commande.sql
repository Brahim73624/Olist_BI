select
    i.order_id,
    i.order_item_id,
    i.seller_id,
    i.item_price as price,
    i.freight_value
from {{ ref('stg_order_items') }} i
