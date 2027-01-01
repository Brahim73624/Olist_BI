with source as (
    select *, row_number() over (partition by product_id order by product_id) as _row
    from {{ source('olist_raw', 'olist_products_dataset') }}
), translations as (
    select product_category_name, product_category_name_english,
           row_number() over (partition by product_category_name order by product_category_name_english) as _row
    from {{ source('olist_raw', 'product_category_name_translation') }}
)
select p.product_id,
       coalesce(nullif(trim(p.product_category_name), ''), 'inconnue') as category_name,
       coalesce(t.product_category_name_english, 'unknown') as category_name_english,
       try_cast(p.product_name_lenght as integer) as name_length,
       try_cast(p.product_description_lenght as integer) as description_length,
       try_cast(p.product_photos_qty as integer) as photos_qty,
       try_cast(p.product_weight_g as double) as weight_g,
       try_cast(p.product_length_cm as double) as length_cm,
       try_cast(p.product_height_cm as double) as height_cm,
       try_cast(p.product_width_cm as double) as width_cm
from source p left join translations t
  on p.product_category_name = t.product_category_name and t._row = 1
where p._row = 1
