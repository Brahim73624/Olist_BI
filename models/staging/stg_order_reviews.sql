with source as (
    select * from {{ source('olist_raw', 'olist_order_reviews_dataset') }}
), normalized as (
    select review_id, order_id, try_cast(review_score as integer) as review_score,
           try_cast(review_creation_date as timestamp) as review_created_at,
           try_cast(review_answer_timestamp as timestamp) as review_answered_at
    from source
), ranked as (
    select *, row_number() over (partition by order_id order by review_created_at desc nulls last, review_id desc) as _row
    from normalized
)
select review_id, order_id, review_score, review_created_at, review_answered_at
from ranked where _row = 1
