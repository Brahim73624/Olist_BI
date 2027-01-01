select order_id, order_item_id, count(*) as row_count
from {{ ref('fact_detail_commande') }}
group by order_id, order_item_id
having count(*) > 1
