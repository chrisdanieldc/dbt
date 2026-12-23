{# ' EMMA ' becomes 'Emma'. Blank text becomes null, so a not_null test can catch it. #}
{% macro proper_case(column_name) -%}
    upper(substring(nullif(trim({{ column_name }}), ''), 1, 1))
        || lower(substring(trim({{ column_name }}), 2))
{%- endmacro %}
