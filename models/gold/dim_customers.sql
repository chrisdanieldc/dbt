{{ config(materialized='table') }}

select
    customer_id,
    concat(first_name, ' ', last_name) as full_name,
    email,
    country_code,
    case country_code
        when 'US' then 'United States'
        when 'GB' then 'United Kingdom'
        when 'DE' then 'Germany'
        when 'CA' then 'Canada'
    end as country_name,
    city,
    segment,
    signup_date
from {{ ref('silver_customers') }}
