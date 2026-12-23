{{ config(materialized='table') }}

-- Bronze: an unchanged copy of the raw data, plus when and where it was loaded from.
select
    *,
    'raw_sale_items' as source_table,
    {{ dbt.current_timestamp() }} as bronze_loaded_at,
    '{{ invocation_id }}' as bronze_run_id
from {{ ref('raw_sale_items') }}
