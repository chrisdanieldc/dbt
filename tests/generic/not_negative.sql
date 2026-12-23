{# A test passes when its query returns no rows. This one looks for values below zero. #}
{% test not_negative(model, column_name) %}
select *
from {{ model }}
where {{ column_name }} < 0
{% endtest %}
