#!/usr/bin/env python3
import csv
import os
import random
from datetime import date, timedelta
from decimal import Decimal, ROUND_HALF_UP

random.seed(42)

OUTPUT_DIR = os.path.join(os.path.dirname(os.path.dirname(__file__)), "data")
os.makedirs(OUTPUT_DIR, exist_ok=True)

# Helpers

def money(val: float) -> str:
    return str(Decimal(val).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP))


def daterange(start: date, end: date):
    for n in range(int((end - start).days) + 1):
        yield start + timedelta(n)


# Static pools
first_names = [
    "Alice", "Bob", "Charlie", "Diana", "Ethan", "Fiona", "George", "Hannah",
    "Ian", "Julia", "Kevin", "Laura", "Mike", "Nina", "Oscar", "Paula",
    "Quinn", "Rita", "Sam", "Tina", "Uma", "Victor", "Wendy", "Xavier",
    "Yara", "Zane", "Noah", "Mia", "Liam", "Ava",
]
last_names = [
    "Smith", "Johnson", "Williams", "Brown", "Jones", "Miller", "Davis",
    "Garcia", "Rodriguez", "Wilson", "Martinez", "Anderson", "Taylor",
    "Thomas", "Hernandez", "Moore", "Martin", "Jackson", "Thompson",
    "White", "Lopez", "Lee", "Gonzalez", "Harris", "Clark",
]
cities = [
    ("New York", "NY", "USA"),
    ("Los Angeles", "CA", "USA"),
    ("Chicago", "IL", "USA"),
    ("Houston", "TX", "USA"),
    ("Phoenix", "AZ", "USA"),
    ("London", "ENG", "UK"),
    ("Manchester", "ENG", "UK"),
    ("Birmingham", "ENG", "UK"),
    ("Toronto", "ON", "Canada"),
    ("Vancouver", "BC", "Canada"),
    ("Montreal", "QC", "Canada"),
    ("Sydney", "NSW", "Australia"),
    ("Melbourne", "VIC", "Australia"),
    ("Brisbane", "QLD", "Australia"),
]

categories = [
    ("Electronics", ["Acme", "Globex", "Innotech", "Cyberdyne"]),
    ("Home", ["Homely", "NestCo", "CasaPro"]),
    ("Beauty", ["GlowLab", "Naturalis", "Belle"]),
    ("Sports", ["Athletica", "ProFit", "Peak"]),
    ("Books", ["Penguin", "Harper", "Orion"]),
    ("Toys", ["PlayTime", "FunWorks", "ToyCo"]),
    ("Grocery", ["FreshCo", "GreenFarm", "Daily"]),
    ("Clothing", ["StyleX", "UrbanWear", "Classic"]),
]

product_names = [
    "Smartphone", "Laptop", "Headphones", "Blender", "Vacuum Cleaner", "Face Cream",
    "Shampoo", "Running Shoes", "Yoga Mat", "Novel", "Cookbook", "Action Figure",
    "Board Game", "Chocolate", "Coffee Beans", "T-Shirt", "Jeans", "Jacket",
    "Tablet", "Smartwatch", "Camera", "Microwave", "Toaster", "Sofa Cover",
    "Serum", "Dumbbells", "Tennis Racket", "Notebook", "Puzzle", "Tea Pack",
    "Dress", "Sneakers", "Tripod", "Earbuds", "Gaming Mouse", "Backpack",
    "Water Bottle", "Sunscreen", "Hair Dryer", "Wireless Charger",
]

# Configuration (adjust volumes if needed)
NUM_CUSTOMERS = 30
NUM_PRODUCTS = 40
NUM_ORDERS = 120
MIN_ITEMS_PER_ORDER = 1
MAX_ITEMS_PER_ORDER = 5
START_DATE = date(2024, 1, 1)
END_DATE = date(2024, 12, 31)

# 1) Customers
customers = []
for cid in range(1, NUM_CUSTOMERS + 1):
    fn = random.choice(first_names)
    ln = random.choice(last_names)
    city, state, country = random.choice(cities)
    email = f"{fn.lower()}.{ln.lower()}{cid}@example.com"
    phone = f"555-{random.randint(100, 999)}-{random.randint(1000, 9999)}"
    signup = START_DATE - timedelta(days=random.randint(30, 400))
    customers.append({
        "customer_id": cid,
        "first_name": fn,
        "last_name": ln,
        "email": email,
        "phone": phone,
        "city": city,
        "state": state,
        "country": country,
        "signup_date": signup.isoformat(),
    })

# 2) Products
products = []
for pid in range(1, NUM_PRODUCTS + 1):
    cat, brands = random.choice(categories)
    brand = random.choice(brands)
    name = random.choice(product_names)
    price = round(random.uniform(5.0, 1200.0), 2)
    active = random.random() > 0.08  # ~92% active
    products.append({
        "product_id": pid,
        "product_name": f"{brand} {name}",
        "category": cat,
        "brand": brand,
        "price": money(price),
        "active": "true" if active else "false",
    })

# 3) Orders and Order Items
orders = []
order_items = []
order_totals = {}

payment_methods = ["Credit Card", "PayPal", "Bank Transfer", "Cash"]
statuses = ["PLACED", "SHIPPED", "DELIVERED", "CANCELLED", "RETURNED"]

for oid in range(1, NUM_ORDERS + 1):
    customer = random.choice(customers)
    odate = START_DATE + timedelta(days=random.randint(0, (END_DATE - START_DATE).days))
    status = random.choices(statuses, weights=[0.2, 0.25, 0.45, 0.06, 0.04], k=1)[0]
    payment = random.choice(payment_methods)
    ship_city, ship_state, ship_country = customer["city"], customer["state"], customer["country"]

    orders.append({
        "order_id": oid,
        "customer_id": customer["customer_id"],
        "order_date": odate.isoformat(),
        "status": status,
        "payment_method": payment,
        "total_amount": "0.00",  # placeholder, computed after items
        "shipping_city": ship_city,
        "shipping_state": ship_state,
        "shipping_country": ship_country,
    })

    num_items = random.randint(MIN_ITEMS_PER_ORDER, MAX_ITEMS_PER_ORDER)
    order_total = Decimal("0.00")
    chosen_product_ids = random.sample(range(1, NUM_PRODUCTS + 1), k=num_items)

    for idx, pid in enumerate(chosen_product_ids, start=1):
        product = products[pid - 1]
        qty = random.randint(1, 4)
        unit_price = Decimal(product["price"])  # as Decimal
        # Occasional discount up to 20% of line value
        discount = Decimal("0.00")
        if random.random() < 0.25:
            max_disc = (unit_price * qty) * Decimal("0.20")
            discount = (Decimal(random.random()) * max_disc).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)

        line_total = (unit_price * qty) - discount
        order_total += line_total

        order_items.append({
            "order_item_id": len(order_items) + 1,
            "order_id": oid,
            "product_id": pid,
            "quantity": qty,
            "unit_price": money(float(unit_price)),
            "discount": money(float(discount)),
            "line_total": money(float(line_total)),
        })

    order_totals[oid] = money(float(order_total))

# Update totals in orders
for o in orders:
    o["total_amount"] = order_totals[o["order_id"]]

# 4) Write CSVs (with headers)

def write_csv(filename: str, fieldnames: list[str], rows: list[dict]):
    path = os.path.join(OUTPUT_DIR, filename)
    with open(path, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)
    print(f"Wrote {len(rows)} rows -> {path}")

write_csv(
    "customers.csv",
    [
        "customer_id", "first_name", "last_name", "email", "phone",
        "city", "state", "country", "signup_date",
    ],
    customers,
)

write_csv(
    "products.csv",
    ["product_id", "product_name", "category", "brand", "price", "active"],
    products,
)

write_csv(
    "orders.csv",
    [
        "order_id", "customer_id", "order_date", "status", "payment_method",
        "total_amount", "shipping_city", "shipping_state", "shipping_country",
    ],
    orders,
)

write_csv(
    "order_items.csv",
    [
        "order_item_id", "order_id", "product_id", "quantity", "unit_price",
        "discount", "line_total",
    ],
    order_items,
)
