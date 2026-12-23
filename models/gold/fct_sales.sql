{{ config(materialized='table') }}

-- Fact table. One row is one product line in one sale.
with items as (

    select
        *,
        cast(quantity * unit_price as decimal(12, 2)) as gross_amount,
        cast(quantity * unit_price * discount_pct / 100 as decimal(12, 2)) as discount_amount
    from {{ ref('silver_sale_items') }}

)

select
    items.sale_item_id,
    items.sale_id,

    -- Keys that join to the dimension tables
    sales.customer_id,
    items.product_id,
    sales.sale_date,

    -- Details of the sale
    sales.sale_status,
    sales.sales_channel,
    sales.payment_method,
    holidays.holiday_name,
    holidays.holiday_name is not null as is_holiday,

    -- Numbers to add up
    items.quantity,
    items.unit_price,
    items.gross_amount,
    items.discount_amount,
    items.gross_amount - items.discount_amount as net_amount
from items
inner join {{ ref('silver_sales') }} as sales
    on items.sale_id = sales.sale_id
inner join {{ ref('silver_customers') }} as customers
    on sales.customer_id = customers.customer_id
left join {{ ref('silver_sale_holidays') }} as holidays
    on sales.sale_date = holidays.sale_date
    and customers.country_code = holidays.country_code
