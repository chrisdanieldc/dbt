{{ config(materialized='table') }}

{% set month_names = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August',
                      'September', 'October', 'November', 'December'] %}

-- One row per day, so reports can group by month or quarter and also show days with no sales.
with days as (

    {{ dbt.date_spine(
        'day',
        "cast('" ~ var('date_start') ~ "' as date)",
        "cast('" ~ var('date_end') ~ "' as date)"
    ) }}

),

typed as (

    select cast(date_day as date) as date_day
    from days

)

select
    date_day,
    cast(extract(year from date_day) as int) as year_number,
    cast(extract(quarter from date_day) as int) as quarter_number,
    cast(extract(month from date_day) as int) as month_number,
    case extract(month from date_day)
        {%- for month_name in month_names %}
        when {{ loop.index }} then '{{ month_name }}'
        {%- endfor %}
    end as month_name,
    cast(date_trunc('month', date_day) as date) as month_start,
    cast({{ iso_weekday('date_day') }} as int) as weekday_number,
    {{ iso_weekday('date_day') }} in (6, 7) as is_weekend
from typed
