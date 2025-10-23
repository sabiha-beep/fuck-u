#!/usr/bin/env python3
"""
Data Generator for Hive Data Warehouse
Generates realistic sample data for customers, products, and orders tables
"""

import csv
import random
from datetime import datetime, timedelta
from decimal import Decimal

# Set random seed for reproducible data
random.seed(42)

# Customer data
first_names = ['John', 'Jane', 'Michael', 'Sarah', 'David', 'Emily', 'Robert', 'Jessica', 'William', 'Ashley',
               'James', 'Amanda', 'Christopher', 'Jennifer', 'Daniel', 'Lisa', 'Matthew', 'Nancy', 'Anthony', 'Karen',
               'Mark', 'Betty', 'Donald', 'Helen', 'Steven', 'Sandra', 'Paul', 'Donna', 'Andrew', 'Carol',
               'Joshua', 'Ruth', 'Kenneth', 'Sharon', 'Kevin', 'Michelle', 'Brian', 'Laura', 'George', 'Sarah',
               'Edward', 'Kimberly', 'Ronald', 'Deborah', 'Timothy', 'Dorothy', 'Jason', 'Lisa', 'Jeffrey', 'Nancy']

last_names = ['Smith', 'Johnson', 'Williams', 'Brown', 'Jones', 'Garcia', 'Miller', 'Davis', 'Rodriguez', 'Martinez',
              'Hernandez', 'Lopez', 'Gonzalez', 'Wilson', 'Anderson', 'Thomas', 'Taylor', 'Moore', 'Jackson', 'Martin',
              'Lee', 'Perez', 'Thompson', 'White', 'Harris', 'Sanchez', 'Clark', 'Ramirez', 'Lewis', 'Robinson',
              'Walker', 'Young', 'Allen', 'King', 'Wright', 'Scott', 'Torres', 'Nguyen', 'Hill', 'Flores',
              'Green', 'Adams', 'Nelson', 'Baker', 'Hall', 'Rivera', 'Campbell', 'Mitchell', 'Carter', 'Roberts']

cities_states = [
    ('New York', 'NY', 'USA'), ('Los Angeles', 'CA', 'USA'), ('Chicago', 'IL', 'USA'), ('Houston', 'TX', 'USA'),
    ('Phoenix', 'AZ', 'USA'), ('Philadelphia', 'PA', 'USA'), ('San Antonio', 'TX', 'USA'), ('San Diego', 'CA', 'USA'),
    ('Dallas', 'TX', 'USA'), ('San Jose', 'CA', 'USA'), ('Austin', 'TX', 'USA'), ('Jacksonville', 'FL', 'USA'),
    ('Fort Worth', 'TX', 'USA'), ('Columbus', 'OH', 'USA'), ('Charlotte', 'NC', 'USA'), ('San Francisco', 'CA', 'USA'),
    ('Indianapolis', 'IN', 'USA'), ('Seattle', 'WA', 'USA'), ('Denver', 'CO', 'USA'), ('Washington', 'DC', 'USA'),
    ('Boston', 'MA', 'USA'), ('El Paso', 'TX', 'USA'), ('Nashville', 'TN', 'USA'), ('Detroit', 'MI', 'USA'),
    ('Oklahoma City', 'OK', 'USA'), ('Portland', 'OR', 'USA'), ('Las Vegas', 'NV', 'USA'), ('Memphis', 'TN', 'USA'),
    ('Louisville', 'KY', 'USA'), ('Baltimore', 'MD', 'USA'), ('Milwaukee', 'WI', 'USA'), ('Albuquerque', 'NM', 'USA'),
    ('Tucson', 'AZ', 'USA'), ('Fresno', 'CA', 'USA'), ('Sacramento', 'CA', 'USA'), ('Mesa', 'AZ', 'USA'),
    ('Kansas City', 'MO', 'USA'), ('Atlanta', 'GA', 'USA'), ('Long Beach', 'CA', 'USA'), ('Colorado Springs', 'CO', 'USA'),
    ('Raleigh', 'NC', 'USA'), ('Miami', 'FL', 'USA'), ('Virginia Beach', 'VA', 'USA'), ('Omaha', 'NE', 'USA'),
    ('Oakland', 'CA', 'USA'), ('Minneapolis', 'MN', 'USA'), ('Tulsa', 'OK', 'USA'), ('Arlington', 'TX', 'USA'),
    ('Tampa', 'FL', 'USA'), ('New Orleans', 'LA', 'USA'), ('Wichita', 'KS', 'USA'), ('Cleveland', 'OH', 'USA')
]

customer_tiers = ['Bronze', 'Silver', 'Gold', 'Platinum']

# Product data
categories = ['Electronics', 'Clothing', 'Home & Garden', 'Sports', 'Books', 'Beauty', 'Automotive', 'Toys']
subcategories = {
    'Electronics': ['Smartphones', 'Laptops', 'Tablets', 'Headphones', 'Cameras', 'Gaming'],
    'Clothing': ['Men\'s Apparel', 'Women\'s Apparel', 'Kids\' Clothing', 'Shoes', 'Accessories'],
    'Home & Garden': ['Furniture', 'Kitchen', 'Bathroom', 'Garden Tools', 'Lighting', 'Decor'],
    'Sports': ['Fitness', 'Outdoor', 'Team Sports', 'Water Sports', 'Winter Sports'],
    'Books': ['Fiction', 'Non-Fiction', 'Textbooks', 'Children\'s Books', 'E-books'],
    'Beauty': ['Skincare', 'Makeup', 'Hair Care', 'Fragrances', 'Bath & Body'],
    'Automotive': ['Parts', 'Accessories', 'Tools', 'Maintenance', 'Electronics'],
    'Toys': ['Action Figures', 'Board Games', 'Educational', 'Outdoor Toys', 'Electronic Toys']
}

brands = ['Nike', 'Apple', 'Samsung', 'Sony', 'Adidas', 'Microsoft', 'Canon', 'Dell', 'HP', 'LG',
          'Samsung', 'Toyota', 'Honda', 'BMW', 'Mercedes', 'Coca-Cola', 'Pepsi', 'McDonald\'s', 'Starbucks',
          'Amazon', 'Google', 'Facebook', 'Netflix', 'Disney', 'Marvel', 'DC Comics', 'Lego', 'Mattel',
          'Fisher-Price', 'Hasbro', 'EA Sports', 'Ubisoft', 'Activision', 'Blizzard', 'Valve', 'Steam']

order_statuses = ['Pending', 'Shipped', 'Delivered', 'Cancelled']
payment_methods = ['Credit Card', 'PayPal', 'Bank Transfer', 'Apple Pay', 'Google Pay']

def generate_phone():
    return f"{random.randint(100, 999)}-{random.randint(100, 999)}-{random.randint(1000, 9999)}"

def generate_email(first_name, last_name):
    domains = ['gmail.com', 'yahoo.com', 'hotmail.com', 'outlook.com', 'company.com']
    return f"{first_name.lower()}.{last_name.lower()}@{random.choice(domains)}"

def generate_customers(num_customers=60):
    customers = []
    for i in range(1, num_customers + 1):
        first_name = random.choice(first_names)
        last_name = random.choice(last_names)
        city, state, country = random.choice(cities_states)
        
        # Generate registration date in the last 2 years
        start_date = datetime.now() - timedelta(days=730)
        registration_date = start_date + timedelta(days=random.randint(0, 730))
        
        customer_tier = random.choices(customer_tiers, weights=[40, 30, 20, 10])[0]
        
        # Generate total spent based on tier
        tier_multipliers = {'Bronze': (0, 500), 'Silver': (500, 2000), 'Gold': (2000, 5000), 'Platinum': (5000, 20000)}
        min_spent, max_spent = tier_multipliers[customer_tier]
        total_spent = round(random.uniform(min_spent, max_spent), 2)
        
        customers.append([
            i,  # customer_id
            first_name,
            last_name,
            generate_email(first_name, last_name),
            generate_phone(),
            city,
            state,
            country,
            registration_date.strftime('%Y-%m-%d'),
            customer_tier,
            total_spent
        ])
    
    return customers

def generate_products(num_products=50):
    products = []
    for i in range(1, num_products + 1):
        category = random.choice(categories)
        subcategory = random.choice(subcategories[category])
        brand = random.choice(brands)
        
        # Generate price and cost
        base_price = round(random.uniform(10, 1000), 2)
        cost = round(base_price * random.uniform(0.4, 0.7), 2)  # Cost is 40-70% of price
        
        # Generate stock quantity
        stock_quantity = random.randint(0, 500)
        
        # Generate created date in the last year
        start_date = datetime.now() - timedelta(days=365)
        created_date = start_date + timedelta(days=random.randint(0, 365))
        
        products.append([
            i,  # product_id
            f"{brand} {subcategory} {random.randint(100, 999)}",
            category,
            subcategory,
            brand,
            base_price,
            cost,
            stock_quantity,
            random.choice([True, False]),
            created_date.strftime('%Y-%m-%d')
        ])
    
    return products

def generate_orders(num_orders=80, num_customers=60, num_products=50):
    orders = []
    for i in range(1, num_orders + 1):
        customer_id = random.randint(1, num_customers)
        product_id = random.randint(1, num_products)
        
        # Generate order date in the last year
        start_date = datetime.now() - timedelta(days=365)
        order_date = start_date + timedelta(days=random.randint(0, 365))
        
        quantity = random.randint(1, 10)
        unit_price = round(random.uniform(10, 500), 2)
        discount_percent = round(random.uniform(0, 30), 2)
        
        # Calculate total amount
        subtotal = unit_price * quantity
        discount_amount = subtotal * (discount_percent / 100)
        total_amount = round(subtotal - discount_amount, 2)
        
        shipping_cost = round(random.uniform(0, 50), 2) if total_amount < 100 else 0
        
        orders.append([
            i,  # order_id
            customer_id,
            product_id,
            order_date.strftime('%Y-%m-%d'),
            quantity,
            unit_price,
            total_amount,
            discount_percent,
            shipping_cost,
            random.choice(order_statuses),
            random.choice(payment_methods)
        ])
    
    return orders

# Generate data
print("Generating customer data...")
customers = generate_customers(60)
print("Generating product data...")
products = generate_products(50)
print("Generating order data...")
orders = generate_orders(80, 60, 50)

# Write to CSV files
print("Writing customers.csv...")
with open('customers.csv', 'w', newline='') as f:
    writer = csv.writer(f)
    writer.writerow(['customer_id', 'first_name', 'last_name', 'email', 'phone', 'city', 'state', 'country', 'registration_date', 'customer_tier', 'total_spent'])
    writer.writerows(customers)

print("Writing products.csv...")
with open('products.csv', 'w', newline='') as f:
    writer = csv.writer(f)
    writer.writerow(['product_id', 'product_name', 'category', 'subcategory', 'brand', 'price', 'cost', 'stock_quantity', 'is_active', 'created_date'])
    writer.writerows(products)

print("Writing orders.csv...")
with open('orders.csv', 'w', newline='') as f:
    writer = csv.writer(f)
    writer.writerow(['order_id', 'customer_id', 'product_id', 'order_date', 'quantity', 'unit_price', 'total_amount', 'discount_percent', 'shipping_cost', 'order_status', 'payment_method'])
    writer.writerows(orders)

print(f"Generated {len(customers)} customers, {len(products)} products, and {len(orders)} orders")
print("Data generation complete!")