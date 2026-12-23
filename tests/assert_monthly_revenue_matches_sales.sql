-- The monthly totals must equal the completed sales in the fact table, and the category
-- columns must add up to the total. This fails if a category is missing from the Jinja list.
with monthly as (

    select
        sum(total_revenue) as total,
        sum(electronics_revenue + furniture_revenue + stationery_revenue) as category_total
    from {{ ref('agg_monthly_sales') }}

),

sales as (

    select sum(net_amount) as total
    from {{ ref('fct_sales') }}
    where sale_status = 'completed'

)

select monthly.total, monthly.category_total, sales.total as sales_total
from monthly
cross join sales
where monthly.total <> sales.total or monthly.category_total <> sales.total
