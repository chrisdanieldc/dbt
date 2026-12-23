{{ config(materialized='table') }}

-- Links sales to products: one sale can have many products, and one product many sales.
-- distinct removes exact repeats, so a file sent twice does not double the revenue.
select distinct
    cast(sale_item_id as int) as sale_item_id,
    cast(sale_id as int) as sale_id,
    cast(product_id as int) as product_id,
    cast(quantity as int) as quantity,
    cast(unit_price as decimal(10, 2)) as unit_price,
    cast(discount_pct as int) as discount_pct
from {{ ref('bronze_sale_items') }}
