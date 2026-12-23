{{ config(materialized='table') }}

-- Silver: clean text, real data types, one row per customer.
with cleaned as (

    select
        cast(customer_id as int) as customer_id,
        {{ proper_case('first_name') }} as first_name,
        {{ proper_case('last_name') }} as last_name,
        lower(trim(email)) as email,
        case
            when lower(trim(country)) in ('us', 'u.s.', 'usa', 'united states') then 'US'
            when lower(trim(country)) in ('gb', 'uk', 'united kingdom') then 'GB'
            when lower(trim(country)) in ('de', 'germany', 'deutschland') then 'DE'
            when lower(trim(country)) in ('ca', 'canada') then 'CA'
        end as country_code,
        trim(city) as city,
        lower(trim(segment)) as segment,
        cast(signup_date as date) as signup_date,
        cast(updated_at as timestamp) as updated_at
    from {{ ref('bronze_customers') }}

),

-- A customer can appear more than once. Number the rows, newest first.
numbered as (

    select
        *,
        row_number() over (partition by customer_id order by updated_at desc) as row_num
    from cleaned

)

select
    customer_id,
    first_name,
    last_name,
    email,
    country_code,
    city,
    segment,
    signup_date,
    updated_at
from numbered
where row_num = 1
