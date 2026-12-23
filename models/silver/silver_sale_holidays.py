"""Finds the public holiday, if any, for each country and day that had a sale.

This is a Python model because the `holidays` package already knows the public holidays of
many countries. Doing the same in SQL would mean typing in every holiday by hand.
"""

from functools import lru_cache

import holidays
import pandas as pd


@lru_cache
def get_calendar(country_code):
    """Return the holiday calendar of a country. lru_cache remembers it for the next call."""
    return holidays.country_holidays(country_code)


def get_holiday_name(sale_date, country_code):
    """Return the holiday name, or None on a normal day."""
    return get_calendar(country_code).get(sale_date)


def to_pandas(table):
    """Databricks gives a Spark table and DuckDB gives a DuckDB table. Return pandas for both."""
    if hasattr(table, "toPandas"):
        return table.toPandas()
    return table.df()


def model(dbt, session):
    dbt.config(
        materialized="table",
        # These three settings are used only on Databricks, to install the package there.
        submission_method="serverless_cluster",
        environment_key="holidays_env",
        environment_dependencies=["holidays==0.111"],
    )

    sales = to_pandas(dbt.ref("silver_sales"))
    customers = to_pandas(dbt.ref("silver_customers"))

    # One row for each day and country.
    days = sales.merge(customers, on="customer_id")[["sale_date", "country_code"]].drop_duplicates()
    days["sale_date"] = pd.to_datetime(days["sale_date"]).dt.date

    names = []
    for row in days.itertuples():
        names.append(get_holiday_name(row.sale_date, row.country_code))
    days["holiday_name"] = names

    # Keep only the days that are a holiday.
    return days[days["holiday_name"].notna()].reset_index(drop=True)
