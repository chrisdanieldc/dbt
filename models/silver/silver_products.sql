{{ config(materialized='table') }}

-- distinct removes exact repeats, in case the same file is sent twice.
select distinct
    cast(product_id as int) as product_id,
    trim(product_name) as product_name,
    lower(trim(category)) as category,
    cast(list_price as decimal(10, 2)) as list_price
from {{ ref('bronze_products') }}
