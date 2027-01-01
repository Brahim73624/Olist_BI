with reviews as (
    select
        r.review_id,
        r.order_id,
        o.customer_id,
        cast(strftime(cast(r.review_created_at as date), '%Y%m%d') as integer) as review_date_id,
        r.review_score,
        row_number() over (
            partition by r.review_id
            order by r.review_created_at desc nulls last, r.order_id
        ) as review_row
    from {{ ref('stg_order_reviews') }} r
    join {{ ref('stg_orders') }} o using (order_id)
    where r.review_id is not null
)
select
    r.review_id,
    r.order_id,
    r.customer_id,
    r.review_date_id,
    r.review_score
from reviews r
where r.review_row = 1
