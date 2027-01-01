with source as (
    select *, row_number() over (partition by seller_id order by seller_id) as _row
    from {{ source('olist_raw', 'olist_sellers_dataset') }}
)
select seller_id, try_cast(seller_zip_code_prefix as integer) as zip_code_prefix,
       lower(trim(seller_city)) as city, upper(trim(seller_state)) as state
from source where _row = 1
