{#
  Day of the week, 1 = Monday to 7 = Sunday. Databricks and DuckDB name this differently.
  adapter.dispatch picks the version whose name starts with the current database, or default__.
#}
{% macro iso_weekday(date_column) -%}
    {{ return(adapter.dispatch('iso_weekday')(date_column)) }}
{%- endmacro %}

{% macro default__iso_weekday(date_column) -%}
    extract(dayofweek_iso from {{ date_column }})
{%- endmacro %}

{% macro duckdb__iso_weekday(date_column) -%}
    extract(isodow from {{ date_column }})
{%- endmacro %}
