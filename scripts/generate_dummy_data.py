"""Create the dummy CSV files in seeds/.

The data is invented. It is messy on purpose (duplicates, extra spaces, mixed upper and
lower case, several spellings of one country) so that the silver layer has work to do.

Run from the project folder:  python scripts/generate_dummy_data.py
"""

import csv
import random
from datetime import date, datetime, timedelta
from pathlib import Path

SEEDS = Path(__file__).resolve().parent.parent / "seeds"
rng = random.Random(42)  # a fixed seed gives the same data on every run

CUSTOMER_COUNT = 120
FIRST_NAMES = ["Emma", "Liam", "Sofia", "Noah", "Mia", "Lucas", "Zoe", "Omar", "Ava", "Ravi"]
LAST_NAMES = ["Smith", "Garcia", "Muller", "Brown", "Rossi", "Khan", "Martin", "Lee", "Silva", "Jones"]
CITIES = {
    "US": ["New York", "Chicago", "Austin"],
    "GB": ["London", "Leeds"],
    "DE": ["Berlin", "Munich"],
    "CA": ["Toronto", "Vancouver"],
}
COUNTRY_SPELLINGS = {
    "US": ["US", "usa", "U.S.", "United States"],
    "GB": ["GB", "uk", "United Kingdom"],
    "DE": ["DE", "Germany", "Deutschland"],
    "CA": ["CA", "canada "],
}
PRODUCTS = [
    ("Laptop", "electronics", 899.00), ("Headphones", "electronics", 129.00),
    ("Monitor", "electronics", 249.00), ("Phone Case", "electronics", 19.50),
    ("Desk", "furniture", 320.00), ("Office Chair", "furniture", 210.00),
    ("Bookshelf", "furniture", 145.00), ("Desk Lamp", "furniture", 39.90),
    ("Notebook", "stationery", 4.50), ("Pen Set", "stationery", 12.00),
    ("Planner", "stationery", 18.00), ("Backpack", "stationery", 65.00),
    ("Keyboard", "electronics", 79.00), ("Filing Cabinet", "furniture", 175.00),
    ("Marker Set", "stationery", 9.50),
]


def write_csv(name, header, rows):
    with open(SEEDS / f"{name}.csv", "w", newline="") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(header)
        writer.writerows(rows)
    print(f"{name}: {len(rows)} rows")


def make_customers(count=CUSTOMER_COUNT):
    rows = []
    for customer_id in range(1, count + 1):
        first, last = rng.choice(FIRST_NAMES), rng.choice(LAST_NAMES)
        country = rng.choice(list(CITIES))
        signup = date(2024, 1, 1) + timedelta(days=rng.randrange(366))
        row = [
            customer_id,
            rng.choice([first, first.upper(), f" {first} "]),
            rng.choice([last, last.lower()]),
            rng.choice([str.lower, str.upper])(f"{first}.{last}{customer_id}@example.com"),
            rng.choice(COUNTRY_SPELLINGS[country]),
            rng.choice(CITIES[country]),
            rng.choice(["consumer", "Consumer", "business", "BUSINESS"]),
            signup,
            datetime.combine(signup, datetime.min.time()),
        ]
        rows.append(row)
        if customer_id % 20 == 0:  # some customers moved, so an older row exists too
            moved = row.copy()
            moved[5] = rng.choice([c for c in CITIES[country] if c != row[5]])
            moved[8] = datetime(2025, 1, 1)
            rows.append(moved)
    return rows


def make_sales(count=600):
    sales, items = [], []
    for sale_id in range(1, count + 1):
        sale_date = date(2025, 1, 1) + timedelta(days=rng.randrange(365))
        status = rng.choices(["completed", "Completed ", "pending", "cancelled"], [70, 15, 5, 10])[0]
        if sale_id == count:  # simulate_new_day completes this sale
            status = "pending"
        updated_at = datetime.combine(sale_date, datetime.min.time()) + timedelta(hours=rng.randrange(24))
        sale = [sale_id, rng.randint(1, CUSTOMER_COUNT), sale_date, status, rng.choice(["online", "store"]),
                rng.choice(["card", "Card", "paypal", "gift_card"]), updated_at]
        sales.append(sale)
        if sale_id % 50 == 0:  # exact duplicate, as if the file was sent twice
            sales.append(sale)

        for product_id in rng.sample(range(1, len(PRODUCTS) + 1), rng.randint(1, 3)):
            price = PRODUCTS[product_id - 1][2]
            items.append([len(items) + 1, sale_id, product_id, rng.randint(1, 4), f"{price:.2f}",
                          rng.choice([0, 0, 0, 10, 20])])
    return sales, items


if __name__ == "__main__":
    products = [[i, name, category, f"{price:.2f}"] for i, (name, category, price) in enumerate(PRODUCTS, 1)]
    sales, items = make_sales()
    write_csv("raw_customers", ["customer_id", "first_name", "last_name", "email", "country", "city",
                                "segment", "signup_date", "updated_at"], make_customers())
    write_csv("raw_products", ["product_id", "product_name", "category", "list_price"], products)
    write_csv("raw_sales", ["sale_id", "customer_id", "sale_date", "status", "sales_channel",
                            "payment_method", "updated_at"], sales)
    write_csv("raw_sale_items", ["sale_item_id", "sale_id", "product_id", "quantity", "unit_price",
                                 "discount_pct"], items)
