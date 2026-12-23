{{ config(materialized='table') }}

select
    customer_id,
    concat(first_name, ' ', last_name) as full_name,
    email,
    country_code,
    city,
    segment,
    signup_date
from {{ ref('silver_customers') }}
