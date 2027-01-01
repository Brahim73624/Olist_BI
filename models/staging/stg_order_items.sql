with source as (
    select * from {{ source('olist_raw', 'olist_order_items_dataset') }}
), deduplicated as (
    select *, row_number() over (partition by order_id, order_item_id order by order_id) as _row from source
)
select order_id, try_cast(order_item_id as integer) as order_item_id, product_id, seller_id,
       try_cast(shipping_limit_date as timestamp) as shipping_limit_at,
       try_cast(price as double) as item_price, try_cast(freight_value as double) as freight_value
from deduplicated where _row = 1
