-- For each month, the total must equal the completed sales in the fact table, and the category
-- columns must add up to the total. This fails if a category is missing from the Jinja list.
with monthly as (

    select
        sale_month,
        total_revenue,
        electronics_revenue + furniture_revenue + stationery_revenue as category_total
    from {{ ref('agg_monthly_sales') }}

),

sales as (

    select
        cast(date_trunc('month', sale_date) as date) as sale_month,
        sum(net_amount) as sales_total
    from {{ ref('fct_sales') }}
    where sale_status = 'completed'
    group by cast(date_trunc('month', sale_date) as date)

)

select
    coalesce(monthly.sale_month, sales.sale_month) as sale_month,
    monthly.total_revenue,
    monthly.category_total,
    sales.sales_total
from monthly
full outer join sales
    on monthly.sale_month = sales.sale_month
where monthly.sale_month is null
    or sales.sale_month is null
    or monthly.total_revenue <> sales.sales_total
    or monthly.category_total <> sales.sales_total
