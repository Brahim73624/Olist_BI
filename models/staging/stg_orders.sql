with source as (
    select * from {{ source('olist_raw', 'olist_orders_dataset') }}
), deduplicated as (
    select *, row_number() over (partition by order_id order by order_purchase_timestamp desc) as _row
    from source
)
select
    order_id,
    customer_id,
    lower(trim(order_status)) as order_status,
    try_cast(order_purchase_timestamp as timestamp) as purchased_at,
    try_cast(order_approved_at as timestamp) as approved_at,
    try_cast(order_delivered_carrier_date as timestamp) as delivered_to_carrier_at,
    try_cast(order_delivered_customer_date as timestamp) as delivered_at,
    try_cast(order_estimated_delivery_date as timestamp) as estimated_delivery_at
from deduplicated where _row = 1
