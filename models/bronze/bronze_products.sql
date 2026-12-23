{{ config(materialized='table') }}

-- Bronze: an unchanged copy of the raw data, plus when and where it was loaded from.
select
    *,
    'raw_products' as source_table,
    {{ dbt.current_timestamp() }} as bronze_loaded_at
from {{ ref('raw_products') }}
