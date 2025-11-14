# ER Diagram - Visual Database Layout

Quick visual guide showing how the 5 tables connect. Pretty standard e-commerce setup.

---

## Complete ER Diagram

```
┌─────────────────────────────────────────────────────────────────────────────────────┐
│                                                                                     │
│                    E-COMMERCE DATABASE STRUCTURE                                    │
│                                                                                     │
│              How 5 Tables Work Together to Run an Online Store                     │
│                                                                                     │
└─────────────────────────────────────────────────────────────────────────────────────┘


                           ┌──────────────────────┐
                           │    CATEGORIES        │
                           │  (Product Types)     │
                           ├──────────────────────┤
                           │ PK category_id       │
                           │    category_name (U) │
                           │    description       │
                           └──────────┬───────────┘
                                      │
                                      │ One category
                                      │ contains
                                      │ many products
                                      │
                                      ▼ Many
                           ┌──────────────────────┐
                           │     PRODUCTS         │
                           │  (What We Sell)      │
                           ├──────────────────────┤
                           │ PK product_id        │
                           │    product_name      │
                           │ FK category_id       │◄────── Points to categories table
                           │    price             │        "Each product has a category"
                           │    stock_quantity    │        ON DELETE RESTRICT
                           │    supplier          │        (Can't delete category with products)
                           │    description       │
                           └──────────┬───────────┘
                                      │
                                      │ One product
                                      │ can be in
                                      │ many orders
                                      │
                                      ▼ Many
                           ┌──────────────────────┐
                           │   ORDER_ITEMS        │
                           │  (Receipt Lines)     │
                           ├──────────────────────┤
                           │ PK order_item_id     │
                           │ FK order_id          │◄──────┐
                           │ FK product_id        │       │
                           │    quantity          │       │ Points to orders table
                           │    unit_price        │       │ "Each line belongs to an order"
                           │    subtotal          │       │ ON DELETE CASCADE
                           └──────────────────────┘       │ (Delete order → delete lines)
                                      ▲                   │
                                      │                   │
                                      │ Many line items   │
                                      │ belong to         │
                                      │ one order         │
                                      │                   │
                           ┌──────────┴───────────┐       │
                           │      ORDERS          │       │
                           │  (Purchase Records)  │───────┘
                           ├──────────────────────┤
                           │ PK order_id          │
                           │ FK customer_id       │◄────────────────┐
                           │    order_date        │                 │
                           │    total_amount      │                 │ Points to customers
                           │    status            │                 │ "Each order has a customer"
                           │    payment_method    │                 │ ON DELETE RESTRICT
                           │    shipping_address  │                 │ (Can't delete customer
                           └──────────────────────┘                 │  with orders)
                                      ▲                             │
                                      │                             │
                                      │ Many orders                 │
                                      │ placed by                   │
                                      │ one customer                │
                                      │                             │
                           ┌──────────┴───────────┐                 │
                           │     CUSTOMERS        │─────────────────┘
                           │   (Who Shops Here)   │
                           ├──────────────────────┤
                           │ PK customer_id       │
                           │    name              │
                           │    email (U)         │
                           │    phone             │
                           │    city              │
                           │    state             │
                           │    country           │
                           │    postal_code       │
                           │    registration_date │
                           └──────────────────────┘
```

---

## Legend

```
PK         Primary Key (unique ID)
FK         Foreign Key (reference to another table)
(U)        Unique constraint
│          Connection line
▼          Points to "many" side
◄──        FK reference arrow

One        Exactly 1
Many       0 or more (0, 1, 10, 100...)
```

---

## The 4 Relationships

### 1. Categories → Products (1:N)

```
CATEGORIES ───→ PRODUCTS
category_id     category_id (FK)
   1 : N
```

**Example:** Electronics → 10 products (Headphones, Watch, Cable, etc.)

**Rule:** Can't delete category with products in it

---

### 2. Customers → Orders (1:N)

```
CUSTOMERS ───→ ORDERS
customer_id     customer_id (FK)
   1 : N
```

**Example:** John Smith → 3 orders ($789.95 total)

**Rule:** Can't delete customer with orders

---

### 3. Orders → Order Items (1:N CASCADE)

```
ORDERS ───→ ORDER_ITEMS
order_id    order_id (FK)
   1 : N
```

**Example:** Order #1 → 4 items (Headphones, Cables, T-Shirts, Mat)

**Special:** CASCADE DELETE - delete order = auto-delete items

---

### 4. Products → Order Items (One-to-Many)

```
      PRODUCTS                    ORDER_ITEMS
┌──────────────────┐         ┌──────────────────┐
│  product_id      │◄───┐    │  order_item_id   │
│  product_name    │    └────│  product_id      │
│  price           │         │  order_id        │
└──────────────────┘         │  quantity        │
                             └──────────────────┘
        ONE                        MANY
         │                           │
         └───────────────────────────┘

Real Example:
Cookware Set (Prod #11) → Appears in 20+ orders
                       → Order #6  (Jacksonville)
                       → Order #7  (San Antonio)
                       → Order #18 (Denver)
                       → Order #23 (Memphis)
                       → (and 16 more...)

Business Rule: Can't delete products that have been ordered
(Preserves order history for returns and analytics)
```

---

## The Hidden Many-to-Many Relationship

### Orders ←→ Products (Through Order Items)

```
     ORDERS              ORDER_ITEMS              PRODUCTS
┌──────────────┐     ┌──────────────────┐     ┌──────────────┐
│  order_id    │◄────│  order_item_id   │────►│  product_id  │
│  customer_id │     │  order_id (FK)   │     │  product_name│
│  order_date  │     │  product_id (FK) │     │  price       │
└──────────────┘     │  quantity        │     └──────────────┘
                     │  unit_price      │
    MANY             │  subtotal        │         MANY
      │              └──────────────────┘           │
      │                   BRIDGE TABLE              │
      └────────────────────┬──────────────────────┘
                           │
                    MANY-TO-MANY


Real Example:

One Order Can Have Many Products:
  Order #1 → Headphones + USB Cable + T-Shirt + Yoga Mat

One Product Can Appear in Many Orders:
  Cookware Set → Order #6 + Order #7 + Order #18 + Order #23...

The order_items table acts as a "bridge" connecting them!
```

---

## Table Details

### categories (10 rows)
```
PK: category_id
    category_name (UNIQUE)
    description
```

### customers (80 rows)
```
PK: customer_id
    name, email (UNIQUE), phone
    city, state, country, postal_code
    registration_date
```

### products (100 rows)
```
PK: product_id
FK: category_id → categories
    product_name, price, stock_quantity
    supplier, description
CHECK: price > 0, stock >= 0
```

### ORDERS Table

```
┌─────────────────────────────────────────────────────┐
│                    ORDERS                           │
├─────────────────────────────────────────────────────┤
│                                                     │
│  Primary Key: order_id (INTEGER)                   │
│  Foreign Key: customer_id → CUSTOMERS              │
│                                                     │
│  Fields:                                            │
│  • order_id         → Unique ID (1-100)            │
│  • customer_id      → Who ordered (FK)             │
│  • order_date       → When ordered                 │
│  • total_amount     → Order total                  │
│  • status           → Current status               │
│  • payment_method   → How they paid                │
│  • shipping_address → Where to ship                │
│                                                     │
│  Status Values:                                     │
│  • Processing (21%)                                 │
│  • Shipped    (20%)                                 │
│  • Delivered  (59%)                                 │
│                                                     │
│  Payment Methods:                                   │
│  • Credit Card                                      │
│  • PayPal                                           │
│  • Debit Card                                       │
│                                                     │
│  Sample Data:                                       │
│  1 | 1 | 2024-01-15 | 179.98 | Delivered | CC |... │
│                                                     │
│  Total Records: 100                                 │
│  Date Range: Jan 15 - Apr 23, 2024                 │
│                                                     │
└─────────────────────────────────────────────────────┘
```

### ORDER_ITEMS Table (The Bridge)

```
┌─────────────────────────────────────────────────────┐
│                 ORDER_ITEMS                         │
├─────────────────────────────────────────────────────┤
│                                                     │
│  Primary Key: order_item_id (INTEGER)              │
│  Foreign Key: order_id → ORDERS (CASCADE DELETE)   │
│  Foreign Key: product_id → PRODUCTS                │
│                                                     │
│  Fields:                                            │
│  • order_item_id → Unique line ID (1-193)          │
│  • order_id      → Which order (FK)                │
│  • product_id    → What product (FK)               │
│  • quantity      → How many                        │
│  • unit_price    → Price each (at time ordered)    │
│  • subtotal      → Line total (qty × price)        │
│                                                     │
│  Constraints:                                       │
│  ✓ quantity > 0  (must order at least 1)           │
│                                                     │
│  Sample Data:                                       │
│  1 | 1 | 1 | 1 | 79.99 | 79.99    (1 headphone)   │
│  2 | 1 | 3 | 2 | 12.99 | 25.98    (2 cables)      │
│                                                     │
│  Total Records: 193                                 │
│  Across 100 Orders                                  │
│                                                     │
│  Special: CASCADE DELETE                            │
│  When an order is deleted, its items auto-delete   │
│                                                     │
└─────────────────────────────────────────────────────┘
```

---

## Data Flow Example: Placing an Order

Let's follow what happens when John Smith buys headphones:

```
STEP 1: Customer Exists
┌──────────────┐
│  CUSTOMERS   │
├──────────────┤
│ ID: 1        │
│ John Smith   │
└──────────────┘
       │
       │ Customer #1 exists, can place order
       ▼

STEP 2: Create Order Record
┌──────────────────┐
│     ORDERS       │
├──────────────────┤
│ ID: 1            │
│ Customer: 1  ────┼──► Points to John
│ Date: Jan 15     │
│ Total: $79.99    │
│ Status: Processing│
└──────────────────┘
       │
       │ Order #1 created
       ▼

STEP 3: Add Product to Order
┌──────────────────┐      ┌──────────────────┐
│  ORDER_ITEMS     │      │    PRODUCTS      │
├──────────────────┤      ├──────────────────┤
│ ID: 1            │      │ ID: 1            │
│ Order: 1     ────┼──►   │ Headphones       │
│ Product: 1   ────┼──────┼──► Price: $79.99 │
│ Qty: 1           │      │ Stock: 150       │
│ Price: $79.99    │      └──────────────────┘
│ Subtotal: $79.99 │
└──────────────────┘

RESULT: Complete order with:
✓ Customer identified
✓ Order header created  
✓ Line item added
✓ Product linked
✓ All relationships valid
```

---

## FK Rules

**Can do:**
- Add product to existing category
- Create order for existing customer
- Delete order (items CASCADE delete)

**Can't do:**
- Add product to non-existent category
- Delete category with products
- Delete customer with orders
- Delete product in order history

---

## Database Statistics

```
┌──────────────────────────────────────────────────────────┐
│                 BY THE NUMBERS                           │
├──────────────────────────────────────────────────────────┤
│                                                          │
│  Total Records: 483                                      │
│                                                          │
│  Categories:      10 product types                       │
│  Customers:       80 registered users                    │
│  Products:       100 items in catalog                    │
│  Orders:         100 purchases made                      │
│  Order Items:    193 individual line items               │
│                                                          │
│  Relationships:                                          │
│  • 4 foreign key connections                             │
│  • 3 restricted deletes (preserve history)               │
│  • 1 cascade delete (auto-cleanup)                       │
│                                                          │
│  Data Quality:                                           │
│  • 2 unique constraints (email, category name)           │
│  • 3 check constraints (positive prices, quantities)     │
│  • 0 orphaned records (all FKs valid)                    │
│                                                          │
│  Business Metrics:                                       │
│  • Total Revenue: $26,123.13                             │
│  • Average Order: $261.23                                │
│  • Most Popular: Home & Kitchen (46 items sold)          │
│  • Order Dates: Jan 15 - Apr 23, 2024                    │
│                                                          │
└──────────────────────────────────────────────────────────┘
```

---

## Quick Reference: Table Purposes

| Table | What It Stores | Think Of It As... |
|-------|----------------|-------------------|
| **categories** | Product types | Department signs in a store |
| **customers** | Who shops here | Membership database |
| **products** | What we sell | Product catalog/shelf |
| **orders** | Purchase records | Receipt headers |
| **order_items** | What's in each order | Receipt line items |

---

## Entity Cardinality Summary

```
Relationship Type          Example                    Multiplicity
─────────────────────────────────────────────────────────────────
One-to-Many (1:N)         Category → Products         1 : N
One-to-Many (1:N)         Customer → Orders           1 : N  
One-to-Many (1:N)         Order → Order Items         1 : N
One-to-Many (1:N)         Product → Order Items       1 : N
Many-to-Many (M:N)        Orders ←→ Products          M : N
                          (via order_items bridge)

Where:
  1 = Exactly one
  N = Zero or more (0, 1, 2, 3, ...)
  M = Many (same as N)
```

---

---

*Created: Nov 2025 | Best viewed in monospace font*
