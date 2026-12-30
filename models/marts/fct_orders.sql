{{ config(materialized='table') }}

with order_items_by_order as (
    select
        order_id,
        count(*) as items_count,
        cast(sum(price) as decimal(10, 2)) as items_amount,
        cast(sum(freight_value) as decimal(10, 2)) as freight_amount
    from {{ ref('stg_order_items') }}
    group by order_id
),
payments_by_order as (
    select
        order_id,
        cast(sum(payment_value) as decimal(10, 2)) as payment_amount
    from {{ ref('stg_order_payments') }}
    group by order_id
)
select
    orders.order_id,
    orders.customer_id,
    orders.order_status,
    orders.order_purchase_timestamp,
    orders.order_delivered_customer_date,
    coalesce(order_items_by_order.items_count, 0) as items_count,
    cast(
        coalesce(order_items_by_order.items_amount, cast(0 as decimal(10, 2)))
        as decimal(10, 2)
    ) as items_amount,
    cast(
        coalesce(order_items_by_order.freight_amount, cast(0 as decimal(10, 2)))
        as decimal(10, 2)
    ) as freight_amount,
    cast(
        coalesce(payments_by_order.payment_amount, cast(0 as decimal(10, 2)))
        as decimal(10, 2)
    ) as payment_amount
from {{ ref('stg_orders') }} as orders
left join order_items_by_order
    on orders.order_id = order_items_by_order.order_id
left join payments_by_order
    on orders.order_id = payments_by_order.order_id
