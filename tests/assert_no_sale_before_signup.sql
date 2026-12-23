-- A customer cannot buy something before the day they signed up.
select
    sales.sale_id,
    sales.sale_date,
    customers.signup_date
from {{ ref('fct_sales') }} as sales
inner join {{ ref('dim_customers') }} as customers
    on sales.customer_id = customers.customer_id
where sales.sale_date < customers.signup_date
