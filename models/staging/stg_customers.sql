with source as (
    select *, row_number() over (partition by customer_id order by customer_id) as _row
    from {{ source('olist_raw', 'olist_customers_dataset') }}
)
select customer_id, customer_unique_id, try_cast(customer_zip_code_prefix as integer) as zip_code_prefix,
       lower(trim(customer_city)) as city, upper(trim(customer_state)) as state
from source where _row = 1
