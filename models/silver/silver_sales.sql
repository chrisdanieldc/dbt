{{
    config(
        materialized='incremental',
        incremental_strategy='merge',
        unique_key='sale_id',
        on_schema_change='append_new_columns'
    )
}}

-- Incremental: the first run loads every sale. Later runs read only new or changed sales
-- and merge them in: a known sale_id is updated, a new sale_id is added.
with cleaned as (

    select
        cast(sale_id as int) as sale_id,
        cast(customer_id as int) as customer_id,
        cast(sale_date as date) as sale_date,
        lower(trim(status)) as sale_status,
        lower(trim(sales_channel)) as sales_channel,
        lower(trim(payment_method)) as payment_method,
        cast(updated_at as timestamp) as updated_at
    from {{ ref('bronze_sales') }}

),

changed as (

    select *
    from cleaned
    {% if is_incremental() %}
    where updated_at >= (
        select max(updated_at) - interval '{{ var("lookback_days") }}' day from {{ this }}
    )
    {% endif %}

),

numbered as (

    select
        *,
        row_number() over (partition by sale_id order by updated_at desc) as row_num
    from changed

)

select
    sale_id,
    customer_id,
    sale_date,
    sale_status,
    sales_channel,
    payment_method,
    updated_at
from numbered
where row_num = 1
