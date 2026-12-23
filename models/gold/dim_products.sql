{{ config(materialized='table') }}

select
    product_id,
    product_name,
    category,
    list_price,
    case
        when list_price < 50 then 'budget'
        when list_price < 250 then 'standard'
        else 'premium'
    end as price_band
from {{ ref('silver_products') }}
