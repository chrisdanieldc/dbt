-- Every sale item in silver must reach the fact table. This lists the ones that did not,
-- which happens if a join in fct_sales finds no match. Repeats are caught by the unique test
-- on fct_sales.sale_item_id.
select
    silver.sale_item_id,
    silver.sale_id
from {{ ref('silver_sale_items') }} as silver
left join {{ ref('fct_sales') }} as gold
    on silver.sale_item_id = gold.sale_item_id
where gold.sale_item_id is null
