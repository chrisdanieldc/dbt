{# Day of the week, 1 = Monday to 7 = Sunday. Databricks and DuckDB name this differently. #}
{% macro iso_weekday(date_column) -%}
    {% if target.type == 'duckdb' -%}
        extract(isodow from {{ date_column }})
    {%- else -%}
        extract(dayofweek_iso from {{ date_column }})
    {%- endif %}
{%- endmacro %}
