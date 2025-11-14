# E-Commerce Database Schema

Hey! This is the database design for an online store project. Pretty straightforward stuff.

## Quick Stats
- 10 categories (Electronics, Clothing, etc.)
- 80 customers
- 100 products
- 100 orders
- 193 line items

**Total:** 483 records across 5 tables

Follows 3NF (Third Normal Form) - basically means no redundant data and everything's organized properly.

---

## The Tables

### categories
```sql
categories(category_id, category_name, description)
```
10 rows. Basic lookup table for product types.

**Keys/Constraints:**
- PK: `category_id`
- UNIQUE: `category_name`

**Sample row:**
```
1 | Electronics | Electronic devices and accessories
```

---

### customers
```sql
customers(customer_id, name, email, phone, city, state, country, postal_code, registration_date)
```
80 rows. Standard customer info - name, contact, address.

**Keys/Constraints:**
- PK: `customer_id`
- UNIQUE: `email` (one account per email)
- NOT NULL: `name`, `email`

**Sample row:**
```
1 | John Smith | john.smith@email.com | +1-555-0101 | New York | NY | USA | 10001 | 2023-01-15
```

*Could've used email as PK but IDs are more stable (people change emails).*

---

### products
```sql
products(product_id, product_name, category_id, price, stock_quantity, supplier, description)
```
100 rows. Product catalog with pricing and inventory.

**Keys/Constraints:**
- PK: `product_id`
- FK: `category_id` → `categories` (RESTRICT delete)
- CHECK: `price > 0`, `stock_quantity >= 0`

**Sample row:**
```
1 | Wireless Bluetooth Headphones | 1 | 79.99 | 150 | TechSound Inc | Premium noise-canceling...
```

*Prices: $8.99-$499.99 | Stock: 25-500 units*

---

### orders
```sql
orders(order_id, customer_id, order_date, total_amount, status, payment_method, shipping_address)
```
100 rows. Order headers (line items are separate in order_items table).

**Keys/Constraints:**
- PK: `order_id`
- FK: `customer_id` → `customers` (RESTRICT delete)

**Sample row:**
```
1 | 1 | 2024-01-15 | 179.98 | Delivered | Credit Card | 123 Main St, New York, NY 10001
```

*Status: Processing 21%, Shipped 20%, Delivered 59%*  
*Payment: Credit Card, PayPal, Debit Card*

---

### order_items
```sql
order_items(order_item_id, order_id, product_id, quantity, unit_price, subtotal)
```
193 rows. Bridge table for orders ↔ products. Your receipt line items.

**Keys/Constraints:**
- PK: `order_item_id`
- FK: `order_id` → `orders` (CASCADE delete - if order goes, items go)
- FK: `product_id` → `products` (RESTRICT - keep order history)
- CHECK: `quantity > 0`

**Sample row:**
```
1 | 1 | 1 | 1 | 79.99 | 79.99   // 1x Headphones in Order #1
```

*Note: subtotal = qty × price. Stored (not calculated) to preserve historical pricing.*

---

## Keys & Relationships

### Primary Keys

All tables use integer surrogate keys. Standard stuff.

| Table | PK | Why? |
|-------|-----|------|
| categories | category_id | Simple |
| customers | customer_id | Emails change |
| products | product_id | Standard |
| orders | order_id | Order # |
| order_items | order_item_id | Line # |

---

### Foreign Keys

4 FKs keeping data consistent:

| Child | FK | Parent | On Delete | Why |
|-------|-----|--------|-----------|-----|
| products | category_id | categories | RESTRICT | Can't orphan products |
| orders | customer_id | customers | RESTRICT | Keep order history |
| order_items | order_id | orders | CASCADE | Items go with order |
| order_items | product_id | products | RESTRICT | Preserve history |

**Quick breakdown:**

1. **products → categories** - Can't delete category with products in it
2. **orders → customers** - Can't delete customers with orders (business rule)
3. **order_items → orders** - Delete order = auto-delete items (CASCADE)
4. **order_items → products** - Can't delete products in order history

---

### Candidate Keys

**customers.email** is UNIQUE (could be PK but didn't use it):
- Emails change → update hell
- String joins slower than int
- Privacy concerns (emails in logs/URLs)

Still unique though - one account per email.

---

## Data Integrity

**What works:**
```
Product #1 → category 1 (Electronics exists) ✓
Order #1 → customer 1 (John Smith exists) ✓
```

**What fails:**
```
INSERT product with category_id = 99  ✗ No such category
DELETE category #1                     ✗ Products still reference it
DELETE customer #1                     ✗ Has orders
```

**Cascade example:**
```
DELETE order #1  → Auto-deletes items #1, #2, #3, #4 ✓
```

**Constraints:**
- UNIQUE: email, category_name
- NOT NULL: PKs, FKs, name, price
- CHECK: price > 0, quantities >= 0

---

## Normalization

**1NF:** ✓ Atomic values only
```
✓ email: "john@email.com"
✗ emails: "john@email.com, jsmith@work.com"  // bad
```

**2NF:** ✓ No partial dependencies (single-column PKs)

**3NF:** ✓ No transitive deps (mostly)

**Exception:** `customers` has city → state, but kept it because:
- Springfield in 5 states (not unique)
- Saves joins
- Addresses rarely change
- Performance > purity

Could do strict 3NF with separate address table but overkill here.

---

## Cardinality

| Relationship | Type | Example |
|--------------|------|---------|
| categories → products | 1:N | Electronics → 10 products |
| customers → orders | 1:N | John → 3 orders |
| orders → order_items | 1:N | Order #1 → 4 items |
| products → order_items | 1:N | Cookware → 20+ orders |
| orders ←→ products | M:N | Via order_items |

**Examples:**
```
Electronics → 10 products
John Smith → 3 orders ($789.95)
Order #1 → 4 line items
Cookware Set → 20+ orders
```

M:N resolved with `order_items` bridge table (standard pattern).

---

## Functional Dependencies

What determines what:

```
categories:    category_id → everything
customers:     customer_id → everything | email → customer_id (unique)
products:      product_id → everything
orders:        order_id → everything
order_items:   order_item_id → everything | qty × price → subtotal
```

*Note: subtotal is derived (qty × price) but stored for historical accuracy and performance.*

---

## ER Diagram

See **[ER_DIAGRAM.md](ER_DIAGRAM.md)** for full visual representation.

Quick ASCII version:

```
        CATEGORIES               PRODUCTS              ORDER_ITEMS
            |                        |                      |
     PK: category_id          PK: product_id        PK: order_item_id
        category_name         FK: category_id       FK: order_id (CASCADE)
        description               product_name       FK: product_id (RESTRICT)
            |                     price                   quantity
            | 1:N                 stock_quantity          unit_price
            └──────────►              |                   subtotal
                                      | 1:N                  |
                                      └──────────►           |
                                                             |
        CUSTOMERS                 ORDERS                     |
            |                        |                       |
     PK: customer_id          PK: order_id                  | 1:N
        name                  FK: customer_id               |
        email (UNIQUE)            order_date                |
        phone                     total_amount              |
        city, state               status              ◄─────┘
        country                   payment_method
        postal_code               shipping_address
        registration_date          |
            |                      |
            | 1:N                  |
            └──────────────────────┘

FK Actions:
- products → categories: ON DELETE RESTRICT
- orders → customers: ON DELETE RESTRICT  
- order_items → orders: ON DELETE CASCADE
- order_items → products: ON DELETE RESTRICT
```

---

## Implementation

**Database File:** `ecommerce.db` (SQLite 3)  
**Import Script:** `scripts/ingest_data.py`  
**Data Files:** `datasets/*.csv` (5 files)

### Schema Creation
```sql
CREATE TABLE categories (
    category_id INTEGER PRIMARY KEY,
    category_name TEXT UNIQUE NOT NULL,
    description TEXT
);

CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    phone TEXT,
    city TEXT,
    state TEXT,
    country TEXT,
    postal_code TEXT,
    registration_date DATE
);

CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    product_name TEXT NOT NULL,
    category_id INTEGER NOT NULL,
    price REAL NOT NULL CHECK(price > 0),
    stock_quantity INTEGER NOT NULL CHECK(stock_quantity >= 0),
    supplier TEXT,
    description TEXT,
    FOREIGN KEY (category_id) REFERENCES categories(category_id) 
        ON DELETE RESTRICT
);

CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    order_date DATE NOT NULL,
    total_amount REAL NOT NULL,
    status TEXT NOT NULL,
    payment_method TEXT,
    shipping_address TEXT,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) 
        ON DELETE RESTRICT
);

CREATE TABLE order_items (
    order_item_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL CHECK(quantity > 0),
    unit_price REAL NOT NULL,
    subtotal REAL NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) 
        ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id) 
        ON DELETE RESTRICT
);
```

### Import Process

Import order respects FKs:
1. categories, customers (no deps)
2. products (needs categories)
3. orders (needs customers)
4. order_items (needs orders + products)

### Execution Results

```
[OK] Connected to database: ecommerce.db
[OK] Foreign keys enabled
[OK] Database schema created successfully
[OK] Imported 10 records into categories
[OK] Imported 80 records into customers
[OK] Imported 100 records into products
[OK] Imported 100 records into orders
[OK] Imported 193 records into order_items
[PASS] All products have valid category references
[PASS] All orders have valid customer references
[PASS] All order items have valid order references
[PASS] All order items have valid product references

Business Metrics:
- Total Revenue: $26,123.13
- Average Order Value: $261.23
- Most Popular Category: Home & Kitchen (46 items sold)
- Top Customer: Kevin Campbell - $949.96

DATABASE INGESTION COMPLETED SUCCESSFULLY
```

---

## Implementation

**Database File:** `ecommerce.db` (SQLite 3)  
**Import Script:** `scripts/ingest_data.py`  
**Data Files:** `datasets/*.csv` (5 files)

Script handles:
- Schema creation with all constraints
- CSV import in correct order (respects FKs)
- Integrity validation
- Business metrics reporting

**Results:**
- 483 records imported successfully
- 0 FK violations
- 0 constraint errors
- All integrity checks passed

**Metrics:**
- Total Revenue: $26,123.13
- Avg Order Value: $261.23
- Top Category: Home & Kitchen (46 items)
- Date Range: Jan 15 - Apr 23, 2024

---

## Summary

Standard e-commerce schema with:
- ✓ 3NF normalization
- ✓ 4 FK relationships
- ✓ Proper constraints (UNIQUE, NOT NULL, CHECK)
- ✓ Star schema pattern (dimension + fact tables)
- ✓ Historical accuracy (prices captured at order time)
- ✓ Referential integrity enforced

Pretty straightforward implementation. Could add indexes on FKs for better query performance, but with only 483 records it's not critical yet.

---

---

*Created: Nov 2025*  
*DB: SQLite 3*  
*Total time: ~30 mins*
