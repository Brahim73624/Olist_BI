with dates as (
    select cast(purchased_at as date) as full_date
    from {{ ref('stg_orders') }} where purchased_at is not null
    union
    select cast(delivered_at as date) as full_date
    from {{ ref('stg_orders') }} where delivered_at is not null
    union
    select cast(estimated_delivery_at as date) as full_date
    from {{ ref('stg_orders') }} where estimated_delivery_at is not null
    union
    select cast(review_created_at as date) as full_date
    from {{ ref('stg_order_reviews') }} where review_created_at is not null
)
select cast(strftime(full_date, '%Y%m%d') as integer) as date_key,
       cast(strftime(full_date, '%Y%m%d') as integer) as date_id,
       full_date, year(full_date) as year, quarter(full_date) as quarter,
       month(full_date) as month, monthname(full_date) as month_name,
       day(full_date) as day_of_month, dayofweek(full_date) as day_of_week
from dates
