select
    cast(review_id as {{ dbt.type_string() }}) as review_id,
    cast(order_id as {{ dbt.type_string() }}) as order_id,
    cast(review_score as integer) as review_score,
    cast(review_comment_title as {{ dbt.type_string() }}) as review_comment_title,
    cast(review_comment_message as {{ dbt.type_string() }}) as review_comment_message,
    cast(review_creation_date as timestamp) as review_creation_date,
    cast(review_answer_timestamp as timestamp) as review_answer_timestamp
from {{ source('raw', 'olist_order_reviews') }}
