/*
====================================================================
COMPREHENSIVE SQL JOINS DEMONSTRATION
E-COMMERCE DATABASE
====================================================================

This script demonstrates ALL types of SQL joins using the 
e-commerce database with 5 tables:
- customers
- orders
- order_items
- products
- categories

Join Types Covered:
1. INNER JOIN
2. LEFT JOIN (LEFT OUTER JOIN)
3. RIGHT JOIN (simulated with LEFT JOIN)
4. FULL OUTER JOIN (simulated with UNION)
5. CROSS JOIN
6. SELF JOIN
7. Multiple table joins
8. Complex joins with subqueries

====================================================================
*/


/*
====================================================================
1. INNER JOIN
====================================================================
Returns only rows where there is a match in BOTH tables
Use Case: Find customers who have placed orders
====================================================================
*/

-- Example 1A: Customers with Orders
SELECT 
    c.customer_id,
    c.name AS customer_name,
    c.email,
    c.city,
    o.order_id,
    o.order_date,
    o.total_amount,
    o.status
FROM 
    customers c
INNER JOIN orders o 
    ON c.customer_id = o.customer_id
ORDER BY 
    c.customer_id, o.order_date;

-- Example 1B: Products with their Category Names
SELECT 
    p.product_id,
    p.product_name,
    p.price,
    p.stock_quantity,
    cat.category_name,
    cat.description
FROM 
    products p
INNER JOIN categories cat 
    ON p.category_id = cat.category_id
ORDER BY 
    cat.category_name, p.product_name;

-- Example 1C: Multi-table INNER JOIN (All 5 tables)
-- Shows complete order details with customer and product info
SELECT 
    c.name AS customer_name,
    c.city,
    c.country,
    o.order_id,
    o.order_date,
    o.status,
    p.product_name,
    cat.category_name,
    oi.quantity,
    oi.unit_price,
    (oi.quantity * oi.unit_price) AS line_total
FROM 
    customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
INNER JOIN categories cat ON p.category_id = cat.category_id
WHERE 
    o.status = 'Delivered'
ORDER BY 
    o.order_date DESC, c.name;


/*
====================================================================
2. LEFT JOIN (LEFT OUTER JOIN)
====================================================================
Returns ALL rows from the left table and matching rows from right table
NULL values appear for non-matching rows from right table
Use Case: Find ALL customers, including those without orders
====================================================================
*/

-- Example 2A: All Customers (with or without orders)
SELECT 
    c.customer_id,
    c.name AS customer_name,
    c.email,
    c.city,
    COUNT(o.order_id) AS total_orders,
    COALESCE(SUM(o.total_amount), 0) AS total_spent
FROM 
    customers c
LEFT JOIN orders o 
    ON c.customer_id = o.customer_id
GROUP BY 
    c.customer_id,
    c.name,
    c.email,
    c.city
ORDER BY 
    total_orders DESC, c.name;

-- Example 2B: Customers Who Have NOT Placed Orders
SELECT 
    c.customer_id,
    c.name AS customer_name,
    c.email,
    c.city,
    c.country,
    c.registration_date
FROM 
    customers c
LEFT JOIN orders o 
    ON c.customer_id = o.customer_id
WHERE 
    o.order_id IS NULL  -- Filter for customers with no orders
ORDER BY 
    c.registration_date DESC;

-- Example 2C: Products Never Ordered
SELECT 
    p.product_id,
    p.product_name,
    cat.category_name,
    p.price,
    p.stock_quantity,
    p.supplier
FROM 
    products p
INNER JOIN categories cat ON p.category_id = cat.category_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
WHERE 
    oi.order_item_id IS NULL  -- Products with no order items
ORDER BY 
    cat.category_name, p.product_name;


/*
====================================================================
3. RIGHT JOIN (Simulated with LEFT JOIN)
====================================================================
SQLite doesn't support RIGHT JOIN, but we can simulate it 
by reversing the table order in a LEFT JOIN
Returns ALL rows from right table and matching rows from left table
====================================================================
*/

-- Example 3A: All Orders (with or without valid customers)
-- This would be RIGHT JOIN in other databases
SELECT 
    o.order_id,
    o.order_date,
    o.total_amount,
    o.status,
    c.customer_id,
    c.name AS customer_name,
    c.email
FROM 
    orders o
LEFT JOIN customers c 
    ON o.customer_id = c.customer_id
ORDER BY 
    o.order_date DESC;

-- Example 3B: All Products (even if category doesn't exist)
-- Simulated RIGHT JOIN
SELECT 
    p.product_id,
    p.product_name,
    p.price,
    cat.category_id,
    cat.category_name
FROM 
    products p
LEFT JOIN categories cat 
    ON p.category_id = cat.category_id
ORDER BY 
    p.product_id;


/*
====================================================================
4. FULL OUTER JOIN (Simulated with UNION)
====================================================================
SQLite doesn't support FULL OUTER JOIN directly
We simulate it using UNION of LEFT JOIN and reverse LEFT JOIN
Returns ALL rows from both tables, with NULLs where no match exists
====================================================================
*/

-- Example 4A: All Customers and All Orders (matched and unmatched)
SELECT 
    c.customer_id,
    c.name AS customer_name,
    c.email,
    o.order_id,
    o.order_date,
    o.total_amount,
    o.status
FROM 
    customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id

UNION

SELECT 
    c.customer_id,
    c.name AS customer_name,
    c.email,
    o.order_id,
    o.order_date,
    o.total_amount,
    o.status
FROM 
    orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE 
    c.customer_id IS NULL  -- Only get orphaned orders
ORDER BY 
    customer_id, order_date;


/*
====================================================================
5. CROSS JOIN (CARTESIAN PRODUCT)
====================================================================
Returns the Cartesian product of both tables
Every row from first table combined with every row from second table
Use Case: Generate all possible combinations
====================================================================
*/

-- Example 5A: All Possible Product-Category Combinations
-- (For demonstration - limited to 5 products and 5 categories)
SELECT 
    p.product_name,
    cat.category_name
FROM 
    (SELECT * FROM products LIMIT 5) p
CROSS JOIN 
    (SELECT * FROM categories LIMIT 5) cat
ORDER BY 
    p.product_name, cat.category_name;

-- Example 5B: Potential Product Recommendations
-- All customers cross-joined with product categories they haven't purchased
SELECT 
    c.customer_id,
    c.name AS customer_name,
    cat.category_name
FROM 
    customers c
CROSS JOIN categories cat
WHERE 
    NOT EXISTS (
        SELECT 1
        FROM orders o
        INNER JOIN order_items oi ON o.order_id = oi.order_id
        INNER JOIN products p ON oi.product_id = p.product_id
        WHERE o.customer_id = c.customer_id
        AND p.category_id = cat.category_id
    )
    AND c.customer_id <= 10  -- Limit to first 10 customers for demo
ORDER BY 
    c.customer_id, cat.category_name;


/*
====================================================================
6. SELF JOIN
====================================================================
A table joined with itself
Use Case: Compare rows within the same table
====================================================================
*/

-- Example 6A: Find customers from the same city
SELECT 
    c1.customer_id AS customer1_id,
    c1.name AS customer1_name,
    c2.customer_id AS customer2_id,
    c2.name AS customer2_name,
    c1.city AS shared_city,
    c1.state,
    c1.country
FROM 
    customers c1
INNER JOIN customers c2 
    ON c1.city = c2.city 
    AND c1.customer_id < c2.customer_id  -- Avoid duplicate pairs
ORDER BY 
    c1.city, c1.name, c2.name;

-- Example 6B: Find products in the same category with similar prices
SELECT 
    p1.product_id AS product1_id,
    p1.product_name AS product1_name,
    p1.price AS product1_price,
    p2.product_id AS product2_id,
    p2.product_name AS product2_name,
    p2.price AS product2_price,
    ABS(p1.price - p2.price) AS price_difference,
    cat.category_name
FROM 
    products p1
INNER JOIN products p2 
    ON p1.category_id = p2.category_id 
    AND p1.product_id < p2.product_id  -- Avoid comparing product with itself
INNER JOIN categories cat 
    ON p1.category_id = cat.category_id
WHERE 
    ABS(p1.price - p2.price) <= 20  -- Products within $20 of each other
ORDER BY 
    cat.category_name, price_difference;

-- Example 6C: Customers who placed orders on the same day
SELECT 
    o1.order_id AS order1_id,
    c1.name AS customer1_name,
    o2.order_id AS order2_id,
    c2.name AS customer2_name,
    o1.order_date AS shared_order_date,
    o1.total_amount AS order1_amount,
    o2.total_amount AS order2_amount
FROM 
    orders o1
INNER JOIN orders o2 
    ON o1.order_date = o2.order_date 
    AND o1.order_id < o2.order_id
INNER JOIN customers c1 ON o1.customer_id = c1.customer_id
INNER JOIN customers c2 ON o2.customer_id = c2.customer_id
ORDER BY 
    o1.order_date DESC, o1.order_id;


/*
====================================================================
7. NATURAL JOIN
====================================================================
Automatically joins on columns with the same name
Note: Not recommended in production due to implicit behavior
====================================================================
*/

-- Example 7A: Natural Join between products and categories
-- Joins on category_id (common column name)
SELECT 
    category_id,
    category_name,
    product_name,
    price
FROM 
    products
NATURAL JOIN categories
ORDER BY 
    category_name, product_name
LIMIT 20;


/*
====================================================================
8. JOIN WITH SUBQUERY (Derived Tables)
====================================================================
Join with a subquery result set
Use Case: Complex aggregations and filtering
====================================================================
*/

-- Example 8A: Customers with above-average order values
SELECT 
    c.customer_id,
    c.name AS customer_name,
    c.city,
    COUNT(o.order_id) AS total_orders,
    AVG(o.total_amount) AS avg_order_value,
    overall_avg.average_order_value AS overall_average
FROM 
    customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
CROSS JOIN (
    SELECT AVG(total_amount) AS average_order_value
    FROM orders
) AS overall_avg
GROUP BY 
    c.customer_id,
    c.name,
    c.city,
    overall_avg.average_order_value
HAVING 
    AVG(o.total_amount) > overall_avg.average_order_value
ORDER BY 
    avg_order_value DESC;

-- Example 8B: Categories with their best-selling product
SELECT 
    cat.category_id,
    cat.category_name,
    best_products.product_name AS bestseller,
    best_products.total_quantity_sold,
    best_products.total_revenue
FROM 
    categories cat
INNER JOIN (
    SELECT 
        p.category_id,
        p.product_name,
        SUM(oi.quantity) AS total_quantity_sold,
        SUM(oi.quantity * oi.unit_price) AS total_revenue,
        ROW_NUMBER() OVER (PARTITION BY p.category_id ORDER BY SUM(oi.quantity * oi.unit_price) DESC) AS rank
    FROM 
        products p
    INNER JOIN order_items oi ON p.product_id = oi.product_id
    GROUP BY 
        p.category_id,
        p.product_id,
        p.product_name
) AS best_products 
    ON cat.category_id = best_products.category_id
WHERE 
    best_products.rank = 1
ORDER BY 
    total_revenue DESC;


/*
====================================================================
9. JOIN WITH AGGREGATION
====================================================================
Combining joins with GROUP BY and aggregate functions
====================================================================
*/

-- Example 9A: Customer Purchase Summary by Category
SELECT 
    c.customer_id,
    c.name AS customer_name,
    c.city,
    c.country,
    cat.category_name,
    COUNT(DISTINCT o.order_id) AS orders_in_category,
    COUNT(oi.order_item_id) AS items_purchased,
    SUM(oi.quantity) AS total_units,
    SUM(oi.quantity * oi.unit_price) AS total_spent,
    AVG(oi.unit_price) AS avg_item_price,
    MIN(o.order_date) AS first_purchase,
    MAX(o.order_date) AS last_purchase
FROM 
    customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
INNER JOIN categories cat ON p.category_id = cat.category_id
WHERE 
    o.status IN ('Delivered', 'Shipped')
GROUP BY 
    c.customer_id,
    c.name,
    c.city,
    c.country,
    cat.category_id,
    cat.category_name
HAVING 
    SUM(oi.quantity * oi.unit_price) > 100
ORDER BY 
    total_spent DESC;

-- Example 9B: Monthly Sales Report by Category
SELECT 
    STRFTIME('%Y-%m', o.order_date) AS order_month,
    cat.category_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT c.customer_id) AS unique_customers,
    SUM(oi.quantity) AS units_sold,
    SUM(oi.quantity * oi.unit_price) AS monthly_revenue,
    ROUND(AVG(o.total_amount), 2) AS avg_order_value
FROM 
    orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
INNER JOIN categories cat ON p.category_id = cat.category_id
WHERE 
    o.status = 'Delivered'
GROUP BY 
    order_month,
    cat.category_id,
    cat.category_name
ORDER BY 
    order_month DESC,
    monthly_revenue DESC;


/*
====================================================================
10. CONDITIONAL JOINS (JOIN with CASE statements)
====================================================================
Using CASE statements in JOIN conditions and SELECT
====================================================================
*/

-- Example 10A: Customer Segmentation based on Purchase Behavior
SELECT 
    c.customer_id,
    c.name AS customer_name,
    c.city,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_spent,
    CASE 
        WHEN SUM(o.total_amount) >= 1000 THEN 'VIP'
        WHEN SUM(o.total_amount) >= 500 THEN 'Gold'
        WHEN SUM(o.total_amount) >= 200 THEN 'Silver'
        ELSE 'Bronze'
    END AS customer_tier,
    CASE 
        WHEN COUNT(DISTINCT o.order_id) >= 3 THEN 'Frequent'
        WHEN COUNT(DISTINCT o.order_id) >= 2 THEN 'Regular'
        ELSE 'Occasional'
    END AS purchase_frequency
FROM 
    customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id AND o.status = 'Delivered'
GROUP BY 
    c.customer_id,
    c.name,
    c.city
ORDER BY 
    total_spent DESC;

-- Example 10B: Product Performance with Status Indicators
SELECT 
    p.product_id,
    p.product_name,
    cat.category_name,
    p.price,
    p.stock_quantity,
    COALESCE(SUM(oi.quantity), 0) AS total_sold,
    CASE 
        WHEN p.stock_quantity = 0 THEN 'Out of Stock'
        WHEN p.stock_quantity <= 50 THEN 'Low Stock'
        WHEN p.stock_quantity <= 100 THEN 'Medium Stock'
        ELSE 'High Stock'
    END AS stock_status,
    CASE 
        WHEN COALESCE(SUM(oi.quantity), 0) >= 20 THEN 'Best Seller'
        WHEN COALESCE(SUM(oi.quantity), 0) >= 10 THEN 'Good Seller'
        WHEN COALESCE(SUM(oi.quantity), 0) > 0 THEN 'Moderate Seller'
        ELSE 'No Sales'
    END AS sales_performance
FROM 
    products p
INNER JOIN categories cat ON p.category_id = cat.category_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY 
    p.product_id,
    p.product_name,
    cat.category_name,
    p.price,
    p.stock_quantity
ORDER BY 
    total_sold DESC,
    p.product_name;


/*
====================================================================
11. OUTER JOIN COMBINATIONS
====================================================================
Combining multiple LEFT JOINs for comprehensive analysis
====================================================================
*/

-- Example 11A: Complete Customer Overview (with or without activity)
SELECT 
    c.customer_id,
    c.name AS customer_name,
    c.email,
    c.city,
    c.country,
    c.registration_date,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT oi.order_item_id) AS total_items,
    COALESCE(SUM(o.total_amount), 0) AS total_spent,
    COUNT(DISTINCT cat.category_id) AS categories_purchased,
    CASE 
        WHEN COUNT(o.order_id) = 0 THEN 'No Activity'
        WHEN COUNT(o.order_id) = 1 THEN 'One-time Buyer'
        WHEN COUNT(o.order_id) <= 3 THEN 'Occasional Buyer'
        ELSE 'Frequent Buyer'
    END AS customer_status
FROM 
    customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id AND o.status IN ('Delivered', 'Shipped')
LEFT JOIN order_items oi ON o.order_id = oi.order_id
LEFT JOIN products p ON oi.product_id = p.product_id
LEFT JOIN categories cat ON p.category_id = cat.category_id
GROUP BY 
    c.customer_id,
    c.name,
    c.email,
    c.city,
    c.country,
    c.registration_date
ORDER BY 
    total_spent DESC;


/*
====================================================================
12. COMPLEX MULTI-TABLE JOINS WITH FILTERING
====================================================================
Advanced queries with multiple joins and complex WHERE clauses
====================================================================
*/

-- Example 12A: High-Value Customers by Geographic Region
SELECT 
    c.country,
    c.state,
    c.city,
    COUNT(DISTINCT c.customer_id) AS customer_count,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity * oi.unit_price) AS total_revenue,
    ROUND(AVG(o.total_amount), 2) AS avg_order_value,
    COUNT(DISTINCT cat.category_id) AS categories_sold
FROM 
    customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
INNER JOIN categories cat ON p.category_id = cat.category_id
WHERE 
    o.status IN ('Delivered', 'Shipped')
    AND o.order_date >= '2024-01-01'
    AND o.total_amount >= 100
GROUP BY 
    c.country,
    c.state,
    c.city
HAVING 
    COUNT(DISTINCT o.order_id) >= 2
ORDER BY 
    total_revenue DESC,
    c.country,
    c.state;

-- Example 12B: Product Category Performance Analysis
SELECT 
    cat.category_id,
    cat.category_name,
    COUNT(DISTINCT p.product_id) AS total_products,
    COUNT(DISTINCT oi.product_id) AS products_sold,
    COUNT(DISTINCT o.order_id) AS orders_containing_category,
    COUNT(DISTINCT c.customer_id) AS unique_customers,
    SUM(oi.quantity) AS total_units_sold,
    SUM(oi.quantity * oi.unit_price) AS total_revenue,
    ROUND(AVG(oi.unit_price), 2) AS avg_selling_price,
    ROUND(SUM(oi.quantity * oi.unit_price) / NULLIF(COUNT(DISTINCT o.order_id), 0), 2) AS revenue_per_order,
    ROUND(100.0 * COUNT(DISTINCT oi.product_id) / COUNT(DISTINCT p.product_id), 2) AS sell_through_rate
FROM 
    categories cat
LEFT JOIN products p ON cat.category_id = p.category_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
LEFT JOIN orders o ON oi.order_id = o.order_id AND o.status = 'Delivered'
LEFT JOIN customers c ON o.customer_id = c.customer_id
GROUP BY 
    cat.category_id,
    cat.category_name
ORDER BY 
    total_revenue DESC NULLS LAST;


/*
====================================================================
ALTERNATIVE QUERY 3: Product Performance by Category
====================================================================
Business Question: Which products are top sellers in each category?
====================================================================
*/

SELECT 
    -- Category information
    cat.category_name,
    
    -- Product information
    p.product_id,
    p.product_name,
    p.price AS current_price,
    p.stock_quantity AS current_stock,
    
    -- Sales metrics
    COUNT(DISTINCT oi.order_id) AS times_ordered,
    SUM(oi.quantity) AS total_quantity_sold,
    
    -- Revenue calculations
    SUM(oi.quantity * oi.unit_price) AS total_revenue,
    AVG(oi.unit_price) AS avg_selling_price,
    
    -- Price comparison
    ROUND(p.price - AVG(oi.unit_price), 2) AS price_difference,
    
    -- Customer reach
    COUNT(DISTINCT o.customer_id) AS unique_buyers

FROM 
    categories cat
    INNER JOIN products p ON cat.category_id = p.category_id
    INNER JOIN order_items oi ON p.product_id = oi.product_id
    INNER JOIN orders o ON oi.order_id = o.order_id
    INNER JOIN customers c ON o.customer_id = c.customer_id

WHERE 
    o.status = 'Delivered'

GROUP BY 
    cat.category_id,
    cat.category_name,
    p.product_id,
    p.product_name,
    p.price,
    p.stock_quantity

HAVING 
    SUM(oi.quantity) >= 5  -- Products sold at least 5 times

ORDER BY 
    cat.category_name ASC,
    total_revenue DESC;


/*
====================================================================
ALTERNATIVE QUERY 4: Multi-Category Customer Analysis
====================================================================
Business Question: Which customers purchase across multiple categories?
====================================================================
*/

SELECT 
    -- Customer information
    c.customer_id,
    c.name AS customer_name,
    c.email,
    c.city,
    c.country,
    c.registration_date,
    
    -- Category diversity metrics
    COUNT(DISTINCT cat.category_id) AS categories_purchased_from,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT p.product_id) AS unique_products,
    
    -- Revenue metrics
    SUM(oi.quantity * oi.unit_price) AS total_spent,
    ROUND(AVG(oi.quantity * oi.unit_price), 2) AS avg_item_value,
    
    -- Category list
    GROUP_CONCAT(DISTINCT cat.category_name, ', ') AS categories_purchased,
    
    -- Order date range
    MIN(o.order_date) AS first_order_date,
    MAX(o.order_date) AS last_order_date,
    
    -- Customer lifetime calculation (days between first and last order)
    JULIANDAY(MAX(o.order_date)) - JULIANDAY(MIN(o.order_date)) AS customer_lifetime_days

FROM 
    customers c
    INNER JOIN orders o ON c.customer_id = o.customer_id
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    INNER JOIN products p ON oi.product_id = p.product_id
    INNER JOIN categories cat ON p.category_id = cat.category_id

WHERE 
    o.status IN ('Delivered', 'Shipped')

GROUP BY 
    c.customer_id,
    c.name,
    c.email,
    c.city,
    c.country,
    c.registration_date

HAVING 
    COUNT(DISTINCT cat.category_id) >= 2  -- Customers who purchased from at least 2 categories

ORDER BY 
    categories_purchased_from DESC,
    total_spent DESC;


/*
====================================================================
ALTERNATIVE QUERY 5: Time-Series Revenue Analysis
====================================================================
Business Question: How does revenue trend over time by category?
====================================================================
*/

SELECT 
    -- Time dimensions
    STRFTIME('%Y-%m', o.order_date) AS order_month,
    STRFTIME('%Y', o.order_date) AS order_year,
    STRFTIME('%m', o.order_date) AS month_number,
    
    -- Category information
    cat.category_name,
    
    -- Order metrics
    COUNT(DISTINCT o.order_id) AS orders_count,
    COUNT(DISTINCT c.customer_id) AS unique_customers,
    
    -- Product metrics
    COUNT(oi.order_item_id) AS items_sold,
    SUM(oi.quantity) AS total_quantity,
    
    -- Revenue metrics
    SUM(oi.quantity * oi.unit_price) AS monthly_revenue,
    AVG(oi.quantity * oi.unit_price) AS avg_item_revenue,
    ROUND(SUM(oi.quantity * oi.unit_price) / COUNT(DISTINCT o.order_id), 2) AS avg_order_value,
    
    -- Revenue growth (compared to total)
    ROUND(
        100.0 * SUM(oi.quantity * oi.unit_price) / 
        SUM(SUM(oi.quantity * oi.unit_price)) OVER (PARTITION BY cat.category_id),
        2
    ) AS pct_of_category_revenue

FROM 
    orders o
    INNER JOIN customers c ON o.customer_id = c.customer_id
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    INNER JOIN products p ON oi.product_id = p.product_id
    INNER JOIN categories cat ON p.category_id = cat.category_id

WHERE 
    o.status IN ('Delivered', 'Shipped')
    AND o.order_date >= '2024-01-01'

GROUP BY 
    order_month,
    order_year,
    month_number,
    cat.category_id,
    cat.category_name

ORDER BY 
    order_month ASC,
    monthly_revenue DESC;


/*
====================================================================
QUERY EXECUTION GUIDE
====================================================================

This script demonstrates 12 different join types and patterns:

1. INNER JOIN - Basic matching records
2. LEFT JOIN - All from left table + matches from right
3. RIGHT JOIN (simulated) - All from right table + matches from left
4. FULL OUTER JOIN (simulated) - All records from both tables
5. CROSS JOIN - Cartesian product
6. SELF JOIN - Table joined with itself
7. NATURAL JOIN - Auto-join on common column names
8. JOIN with Subquery - Complex derived tables
9. JOIN with Aggregation - GROUP BY with joins
10. Conditional Joins - CASE statements in joins
11. Multiple Outer Joins - Complex LEFT JOIN chains
12. Complex Multi-table Joins - Advanced filtering

How to Use:
- Run queries individually or in sequence
- Each query is complete and can run independently
- Modify WHERE clauses and filters for specific needs
- Use LIMIT clause for large result sets during testing

Performance Tips:
- Create indexes on foreign key columns:
  CREATE INDEX idx_orders_customer_id ON orders(customer_id);
  CREATE INDEX idx_order_items_order_id ON order_items(order_id);
  CREATE INDEX idx_order_items_product_id ON order_items(product_id);
  CREATE INDEX idx_products_category_id ON products(category_id);
  
- Add index on frequently filtered columns:
  CREATE INDEX idx_orders_date ON orders(order_date);
  CREATE INDEX idx_orders_status ON orders(status);
  
- Use EXPLAIN QUERY PLAN to analyze performance:
  EXPLAIN QUERY PLAN SELECT ...
  
- Consider creating views for frequently used complex joins:
  CREATE VIEW customer_order_summary AS ...

Join Type Selection Guide:
- Use INNER JOIN when you need only matching records
- Use LEFT JOIN when you need all records from main table
- Use CROSS JOIN for generating combinations (use sparingly)
- Use SELF JOIN for comparing rows within same table
- Avoid NATURAL JOIN in production (too implicit)

Common Pitfalls:
- Forgetting WHERE clause in CROSS JOIN (huge result sets)
- Not handling NULLs in LEFT JOIN results
- Joining without proper indexes (slow performance)
- Using SELECT * with multiple joins (ambiguous columns)
- Not considering data volume when using CROSS JOIN

====================================================================
END OF COMPREHENSIVE JOIN DEMONSTRATIONS
====================================================================
*/
