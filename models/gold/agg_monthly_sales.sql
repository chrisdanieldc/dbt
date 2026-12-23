{{ config(materialized='table') }}

{# To add a category to the report, add it to this list. The loop writes the SQL for it. #}
{% set categories = ['electronics', 'furniture', 'stationery'] %}

-- Completed sales per month, with one revenue column per product category.
select
    cast(date_trunc('month', sales.sale_date) as date) as sale_month,
    count(distinct sales.sale_id) as sales_count,
    sum(sales.quantity) as units_sold,
    sum(sales.net_amount) as total_revenue,
    cast(sum(sales.net_amount) / count(distinct sales.sale_id) as decimal(12, 2)) as average_sale_value,
    {% for category in categories %}
    sum(case when products.category = '{{ category }}' then sales.net_amount else 0 end)
        as {{ category }}_revenue{% if not loop.last %},{% endif %}

    {% endfor %}
from {{ ref('fct_sales') }} as sales
inner join {{ ref('dim_products') }} as products
    on sales.product_id = products.product_id
where sales.sale_status = 'completed'
group by cast(date_trunc('month', sales.sale_date) as date)
