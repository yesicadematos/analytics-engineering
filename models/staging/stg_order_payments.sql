select
    cast(order_id as {{ dbt.type_string() }}) as order_id,
    cast(payment_sequential as integer) as payment_sequential,
    cast(payment_type as {{ dbt.type_string() }}) as payment_type,
    cast(payment_installments as integer) as payment_installments,
    cast(payment_value as decimal(10, 2)) as payment_value
from {{ source('raw', 'olist_order_payments') }}
