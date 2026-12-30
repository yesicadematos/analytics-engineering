select
    cast(order_id as {{ dbt.type_string() }}) as order_id,
    cast(order_item_id as integer) as order_item_id,
    cast(product_id as {{ dbt.type_string() }}) as product_id,
    cast(seller_id as {{ dbt.type_string() }}) as seller_id,
    cast(shipping_limit_date as timestamp) as shipping_limit_date,
    cast(price as decimal(10, 2)) as price,
    cast(freight_value as decimal(10, 2)) as freight_value
from {{ source('raw', 'olist_order_items') }}
