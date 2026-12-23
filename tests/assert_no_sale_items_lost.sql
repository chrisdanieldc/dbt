-- Every sale item in silver must reach the fact table exactly once.
-- This fails if a join in fct_sales drops or repeats rows.
select
    silver.item_count as silver_items,
    gold.item_count as gold_items
from (select count(*) as item_count from {{ ref('silver_sale_items') }}) as silver
cross join (select count(*) as item_count from {{ ref('fct_sales') }}) as gold
where silver.item_count <> gold.item_count
