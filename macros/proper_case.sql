{# ' EMMA ' becomes 'Emma' #}
{% macro proper_case(column_name) -%}
    concat(upper(substring(trim({{ column_name }}), 1, 1)), lower(substring(trim({{ column_name }}), 2)))
{%- endmacro %}
