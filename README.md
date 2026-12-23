# Sales medallion: a dbt project on Databricks

[![dbt checks](https://github.com/chrisdanieldc/dbt/actions/workflows/dbt_checks.yml/badge.svg)](https://github.com/chrisdanieldc/dbt/actions/workflows/dbt_checks.yml)

This project turns messy sales data into clean tables that are ready for reporting. It uses dbt with
the medallion design: **bronze** (raw copy), **silver** (cleaned) and **gold** (ready to report on).

It runs on Databricks, and also on your own computer with DuckDB, so anyone can try it without an
account. All the data is invented.

## How the data flows

```mermaid
flowchart LR
    subgraph raw[Raw CSV files]
        r1[raw_customers]
        r2[raw_products]
        r3[raw_sales]
        r4[raw_sale_items]
    end
    subgraph bronze[Bronze: unchanged copy]
        b1[bronze_customers]
        b2[bronze_products]
        b3[bronze_sales]
        b4[bronze_sale_items]
    end
    subgraph silver[Silver: cleaned]
        s1[silver_customers]
        s2[silver_products]
        s3[silver_sales<br/>incremental]
        s4[silver_sale_items]
        s5[silver_sale_holidays<br/>Python]
    end
    subgraph gold[Gold: ready to report on]
        d1[dim_customers]
        d2[dim_products]
        d3[dim_date]
        f1[fct_sales]
        a1[agg_monthly_sales]
    end
    snap[(customers_snapshot<br/>history)]

    r1 --> b1 --> s1 --> d1
    r2 --> b2 --> s2 --> d2
    r3 --> b3 --> s3 --> f1
    r4 --> b4 --> s4 --> f1
    s1 --> s5
    s3 --> s5 --> f1
    s1 --> f1
    s1 --> snap
    f1 --> a1
    d2 --> a1
```

## The four source tables

- A **customer** can have many **sales**.
- **Sale items** link sales to **products**. One sale can have many products, and one product can be
  in many sales.

```mermaid
erDiagram
    CUSTOMERS ||--o{ SALES : makes
    SALES ||--|{ SALE_ITEMS : contains
    PRODUCTS ||--o{ SALE_ITEMS : "is sold in"
```

## Run it on your computer

You need Python 3.11 to 3.13.

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
cp profiles.yml.example profiles.yml

dbt build        # loads the CSV files, builds every table and runs every test
```

To build one layer only, use its tag: `dbt build --select tag:silver`

To see the tables and their descriptions in a browser: `dbt docs generate && dbt docs serve`

## Run it on Databricks

```bash
cp .env.example .env      # fill in your host, warehouse path and token
source .env
dbt debug --target databricks
dbt build --target databricks
```

`.env` and `profiles.yml` are ignored by git. Never put a token in any other file. The Python model
runs on serverless compute, so your workspace needs serverless jobs turned on.

## See the incremental model and the snapshot work

```bash
dbt run-operation simulate_new_day          # adds one more day of raw data
dbt build --exclude-resource-type seed
```

- `silver_sales` merges only the recent rows instead of all 600 sales. Sale 600 changes from
  `pending` to `completed`, and sale 601 is new.
- `customers_snapshot` now has two rows for customer 1: the old city with an end date, and the new city.

To start again, run `dbt build --full-refresh`. The snapshot keeps its history, as it should.

On Databricks, add `--target databricks` to each of these commands.

## Questions the gold tables answer

```sql
-- Which countries bring in the most revenue?
select customers.country_name, sum(sales.net_amount) as revenue
from dbt_dev_gold.fct_sales as sales
inner join dbt_dev_gold.dim_customers as customers on sales.customer_id = customers.customer_id
where sales.sale_status = 'completed'
group by customers.country_name
order by revenue desc;

-- Do premium products sell better online or in the store?
select sales.sales_channel, sum(sales.quantity) as units
from dbt_dev_gold.fct_sales as sales
inner join dbt_dev_gold.dim_products as products on sales.product_id = products.product_id
where products.price_band = 'premium' and sales.sale_status = 'completed'
group by sales.sales_channel;
```

## Where to find each dbt feature

| Feature | File |
|---|---|
| Table set through `config()` | every dimension and fact table in `models/gold/` |
| Jinja `for` loop and `if` | `models/gold/agg_monthly_sales.sql`, and a loop in `models/gold/dim_date.sql` |
| Python function and PyPI package (`holidays`) | `models/silver/silver_sale_holidays.py` |
| Incremental model with merge | `models/silver/silver_sales.sql` |
| Snapshot (type 2 history) | `snapshots/customers_snapshot.yml` |
| Reusable macros | `macros/` |
| Different SQL per database with `adapter.dispatch` | `macros/iso_weekday.sql` |
| Tests and descriptions | the `.yml` file in each model folder, and `tests/` |
| Automatic checks on GitHub | `.github/workflows/dbt_checks.yml` |

## Why it is built this way

- **Bronze changes nothing.** If a cleaning rule turns out to be wrong, the original data is still
  there to rebuild from.
- **Silver does all the cleaning, once.** Every gold table then uses the same clean data.
- **Gold is a star schema.** `fct_sales` holds the numbers, and the `dim_` tables describe who, what
  and when. This keeps report queries short.
- **One row in `fct_sales` is one product in one sale.** This is the smallest detail available, so it
  can be added up by customer, product or day.
- **Only `silver_sales` is incremental.** Sales grow every day and old ones rarely change. The other
  tables are small, so rebuilding them is simpler and safer.
- **The incremental model looks back 3 days.** This catches rows that arrive a little late. Reading a
  row twice is safe because the merge matches on `sale_id`.
- **The holidays model is in Python** because the package already knows each country's holidays. SQL is
  used everywhere else because it is simpler.
- **The CSV files are loaded with `dbt seed`** to keep the demo self-contained. In a real job, another
  tool would load the raw tables and dbt would read them with `source()`.
