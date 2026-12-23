{#
  Pretend the shop sent one more day of data, so you can watch the incremental model and the
  snapshot react:
    - one new sale with one item
    - sale 600 changes from pending to completed
    - customer 1 moves to a new city

  dbt run-operation simulate_new_day
  dbt build --exclude-resource-type seed
  (Seeds are left out because loading them again would undo the simulation.)
#}
{% macro simulate_new_day() %}
    {% do run_query("insert into " ~ ref('raw_sales') ~ "
        (sale_id, customer_id, sale_date, status, sales_channel, payment_method, updated_at)
        values ('601', '1', '2026-01-02', 'completed', 'online', 'card', '2026-01-02 10:00:00')") %}

    {% do run_query("insert into " ~ ref('raw_sale_items') ~ "
        (sale_item_id, sale_id, product_id, quantity, unit_price, discount_pct)
        values ('100001', '601', '1', '1', '899.00', '0')") %}

    {% do run_query("insert into " ~ ref('raw_sales') ~ "
        (sale_id, customer_id, sale_date, status, sales_channel, payment_method, updated_at)
        select distinct sale_id, customer_id, sale_date, 'completed', sales_channel, payment_method,
               '2026-01-02 11:00:00'
        from " ~ ref('raw_sales') ~ " where sale_id = '600'") %}

    {% do run_query("insert into " ~ ref('raw_customers') ~ "
        (customer_id, first_name, last_name, email, country, city, segment, signup_date, updated_at)
        select customer_id, first_name, last_name, email, country, 'Springfield', segment, signup_date,
               '2026-01-02 12:00:00'
        from " ~ ref('raw_customers') ~ " where customer_id = '1'") %}

    {{ log("Added one new day of raw data.", info=true) }}
{% endmacro %}
