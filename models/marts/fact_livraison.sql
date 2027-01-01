select
    o.order_id,
    o.customer_id,
    cast(strftime(cast(o.purchased_at as date), '%Y%m%d') as integer) as purchase_date_id,
    cast(strftime(cast(o.delivered_at as date), '%Y%m%d') as integer) as delivered_date_id,
    cast(strftime(cast(o.estimated_delivery_at as date), '%Y%m%d') as integer) as estimated_date_id,
    o.delivery_days,
    o.delay_days,
    case when o.is_late = false then 1 when o.is_late = true then 0 else null end as on_time_flag
from {{ ref('int_orders') }} o
where o.order_status = 'delivered'
  and o.delivered_at is not null
