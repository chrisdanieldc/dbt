{{ config(materialized='table') }}

select
    cast(product_id as int) as product_id,
    trim(product_name) as product_name,
    lower(trim(category)) as category,
    cast(list_price as decimal(10, 2)) as list_price
from {{ ref('bronze_products') }}
