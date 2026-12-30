with fct_amounts as (
    select
        sum(items_amount) as items_amount,
        sum(freight_amount) as freight_amount,
        sum(payment_amount) as payment_amount
    from {{ ref('fct_orders') }}
),
source_item_amounts as (
    select
        sum(price) as items_amount,
        sum(freight_value) as freight_amount
    from {{ ref('stg_order_items') }}
),
source_payment_amounts as (
    select sum(payment_value) as payment_amount
    from {{ ref('stg_order_payments') }}
)
select 'items_amount' as amount_name
from fct_amounts
cross join source_item_amounts
where coalesce(fct_amounts.items_amount, 0) <> coalesce(source_item_amounts.items_amount, 0)

union all

select 'freight_amount' as amount_name
from fct_amounts
cross join source_item_amounts
where coalesce(fct_amounts.freight_amount, 0) <> coalesce(source_item_amounts.freight_amount, 0)

union all

select 'payment_amount' as amount_name
from fct_amounts
cross join source_payment_amounts
where coalesce(fct_amounts.payment_amount, 0) <> coalesce(source_payment_amounts.payment_amount, 0)
