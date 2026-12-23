{#
  A test passes when its query returns no rows. This one looks for values below zero.
  Set allow_zero to false for columns where zero is wrong too, such as a quantity.
#}
{% test not_negative(model, column_name, allow_zero=true) %}
select *
from {{ model }}
where {{ column_name }} {{ "<" if allow_zero else "<=" }} 0
{% endtest %}
