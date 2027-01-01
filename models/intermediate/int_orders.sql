with orders as (select * from {{ ref('stg_orders') }}),
payments as (select * from {{ ref('int_order_payments') }}),
reviews as (select * from {{ ref('stg_order_reviews') }})
select o.*,
       p.payment_total, p.max_payment_installments, p.payment_count, p.payment_types,
       r.review_id, r.review_score, r.review_created_at,
       case when o.order_status = 'delivered' and o.delivered_at is not null then true else false end as is_delivered,
       date_diff('day', cast(o.purchased_at as date), cast(o.delivered_at as date)) as delivery_days,
       date_diff('day', cast(o.estimated_delivery_at as date), cast(o.delivered_at as date)) as delay_days,
       case when o.delivered_at is not null and o.estimated_delivery_at is not null
                 then o.delivered_at > o.estimated_delivery_at else null end as is_late
from orders o
left join payments p using (order_id)
left join reviews r using (order_id)
