#!/usr/bin/env python3
import csv
import os
import random
from datetime import datetime, timedelta
from collections import defaultdict

random.seed(42)

PROJECT_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA_DIR = os.path.join(PROJECT_ROOT, 'data')
os.makedirs(DATA_DIR, exist_ok=True)

NUM_CUSTOMERS = 30
NUM_PRODUCTS = 20
NUM_ORDERS = 120
MIN_ITEMS_PER_ORDER = 1
MAX_ITEMS_PER_ORDER = 6

STATES = [
    ("CA", ["Los Angeles", "San Diego", "San Jose", "San Francisco"]),
    ("NY", ["New York", "Buffalo", "Rochester", "Albany"]),
    ("TX", ["Houston", "Austin", "Dallas", "San Antonio"]),
    ("FL", ["Miami", "Orlando", "Tampa", "Jacksonville"]),
    ("WA", ["Seattle", "Tacoma", "Spokane"]),
]

CATEGORIES = [
    ("Electronics", [
        "Wireless Mouse", "Mechanical Keyboard", "USB-C Hub", "Bluetooth Speaker",
        "Noise Cancelling Headphones"]),
    ("Home", [
        "Ceramic Mug", "LED Desk Lamp", "Vacuum Cleaner", "Air Purifier", "Electric Kettle"]),
    ("Books", [
        "Data Engineering 101", "Advanced SQL", "Machine Learning Basics", "Python Cookbook", "NoSQL in Action"]),
    ("Clothing", [
        "Graphic T-Shirt", "Slim Jeans", "Running Shoes", "Baseball Cap", "Hoodie"]),
    ("Beauty", [
        "Moisturizer", "Sunscreen SPF50", "Shampoo", "Conditioner", "Hand Cream"]),
]

START_DATE = datetime(2024, 1, 1)
END_DATE = datetime(2024, 6, 30)


def random_date(start: datetime, end: datetime) -> datetime:
    delta = end - start
    seconds = random.randint(0, int(delta.total_seconds()))
    return start + timedelta(seconds=seconds)


def gen_customers():
    customers = []
    for cid in range(1, NUM_CUSTOMERS + 1):
        state, cities = random.choice(STATES)
        city = random.choice(cities)
        full_name = f"Customer {cid:03d}"
        email = f"customer{cid:03d}@example.com"
        signup_dt = random_date(START_DATE - timedelta(days=90), START_DATE)
        customers.append({
            'customer_id': cid,
            'full_name': full_name,
            'email': email,
            'city': city,
            'state': state,
            'signup_date': signup_dt.strftime('%Y-%m-%d')
        })
    return customers


def gen_products():
    products = []
    pid = 1
    for category, names in CATEGORIES:
        for name in names:
            if pid > NUM_PRODUCTS:
                break
            # Base price by category with some noise
            base = {
                'Electronics': 80,
                'Home': 30,
                'Books': 25,
                'Clothing': 45,
                'Beauty': 20,
            }[category]
            price = round(random.uniform(base * 0.7, base * 1.5), 2)
            products.append({
                'product_id': pid,
                'product_name': name,
                'category': category,
                'unit_price': f"{price:.2f}",
            })
            pid += 1
        if pid > NUM_PRODUCTS:
            break
    # If NUM_PRODUCTS exceeded categories * names, trim; else leave as is
    return products[:NUM_PRODUCTS]


def gen_orders(customers):
    orders = []
    for oid in range(1, NUM_ORDERS + 1):
        cust = random.choice(customers)
        dt = random_date(START_DATE, END_DATE)
        status = random.choices(
            population=["PLACED", "SHIPPED", "DELIVERED", "CANCELLED"],
            weights=[0.15, 0.25, 0.5, 0.10],
            k=1
        )[0]
        orders.append({
            'order_id': oid,
            'customer_id': cust['customer_id'],
            'order_date': dt.strftime('%Y-%m-%d'),
            'order_status': status,
            # total_amount will be updated after items are generated
            'total_amount': 0.0,
        })
    return orders


def gen_order_items(orders, products):
    items = []
    order_totals = defaultdict(float)
    for order in orders:
        n_items = random.randint(MIN_ITEMS_PER_ORDER, MAX_ITEMS_PER_ORDER)
        chosen_products = random.sample(products, k=min(n_items, len(products)))
        for p in chosen_products:
            quantity = random.randint(1, 5)
            unit_price = float(p['unit_price'])
            # Discounts: skew toward 0-10%, with occasional 15-30%
            discount_rate = random.choices(
                [0.0, 0.05, 0.1, 0.15, 0.2, 0.25, 0.3],
                weights=[40, 25, 20, 7, 4, 3, 1],
                k=1
            )[0]
            extended = round(quantity * unit_price * (1 - discount_rate), 2)
            items.append({
                'order_id': order['order_id'],
                'product_id': p['product_id'],
                'quantity': quantity,
                'unit_price': f"{unit_price:.2f}",
                'discount_rate': f"{discount_rate:.2f}",
                'extended_price': f"{extended:.2f}",
            })
            order_totals[order['order_id']] += extended
    # Update orders with totals
    for order in orders:
        order['total_amount'] = round(order_totals[order['order_id']], 2)
    return items


def write_csv(path, rows, headers):
    with open(path, 'w', newline='') as f:
        writer = csv.writer(f)
        # No header for Hive LOAD DATA compatibility
        for r in rows:
            writer.writerow([r[h] for h in headers])


def main():
    customers = gen_customers()
    products = gen_products()
    orders = gen_orders(customers)
    order_items = gen_order_items(orders, products)

    write_csv(os.path.join(DATA_DIR, 'customers.csv'), customers,
              ['customer_id', 'full_name', 'email', 'city', 'state', 'signup_date'])

    write_csv(os.path.join(DATA_DIR, 'products.csv'), products,
              ['product_id', 'product_name', 'category', 'unit_price'])

    write_csv(os.path.join(DATA_DIR, 'orders.csv'), orders,
              ['order_id', 'customer_id', 'order_date', 'order_status', 'total_amount'])

    write_csv(os.path.join(DATA_DIR, 'order_items.csv'), order_items,
              ['order_id', 'product_id', 'quantity', 'unit_price', 'discount_rate', 'extended_price'])

    print(f"Generated data in {DATA_DIR}")


if __name__ == '__main__':
    main()
