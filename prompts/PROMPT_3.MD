PROMPT-3

You are an SQL expert specializing in complex queries and database optimization.

Task: Write a SQL query that joins multiple tables from an e-commerce database and generates meaningful business insights.

Context: The database has these tables:
- customers (customer_id, name, email, city, country, registration_date)
- products (product_id, product_name, category_id, price, stock_quantity)
- categories (category_id, category_name, description)
- orders (order_id, customer_id, order_date, total_amount, status)
- order_items (order_item_id, order_id, product_id, quantity, unit_price)

Think through this step-by-step:
1. Identify what business question would require joining ALL tables
2. Determine the join relationships (which foreign keys connect tables)
3. Decide on the type of joins needed (INNER, LEFT, etc.)
4. Select meaningful columns to display
5. Consider adding aggregations or calculations
6. Add filtering or grouping if appropriate
7. Order results in a meaningful way

Requirements:
- The query MUST join at least 4 tables (preferably all 5)
- Use proper JOIN syntax with clear ON conditions
- Select meaningful columns from each table
- Add at least one calculated field (e.g., total_price = quantity * unit_price)
- Include at least one aggregate function (SUM, COUNT, AVG, etc.)
- Add GROUP BY if using aggregations
- Include WHERE clause for filtering (optional but recommended)
- Order results in a logical way
- Format the query with proper indentation for readability
- Add comments explaining what the query does

Example business questions this query could answer:
- What are the total sales by customer and product category?
- Which customers have purchased products from multiple categories?
- What is the revenue breakdown by category and country?

Output: Provide the complete SQL query with detailed comments explaining each section and what insights it provides.