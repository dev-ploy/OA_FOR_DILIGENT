# Prompt Design Template

## Overview

This document provides a practical template for writing effective prompts that guide language models through complex development tasks. The template uses a structured approach to break down problems and ensure consistent, high-quality outputs.

## Why This Template Works

When working with LLMs, clear structure and explicit instructions lead to better results. This template helps you:
- Break complex tasks into manageable steps
- Communicate requirements without ambiguity
- Get outputs that match your expectations
- Reduce back-and-forth clarification

## Core Template Format

```
ROLE DEFINITION
You are a [specific role/expertise] specializing in [domain/technology].

TASK STATEMENT
Task: [Clear, concise description of what needs to be accomplished]

STEP-BY-STEP REASONING
Think through this step-by-step:
1. [First logical step]
2. [Second logical step]
3. [Third logical step]
...
n. [Final logical step]

REQUIREMENTS
Requirements:
- [Specific requirement 1]
- [Specific requirement 2]
- [Specific requirement 3]
...

CONSTRAINTS
Constraints:
- [Technical constraint 1]
- [Business rule constraint 2]
- [Quality constraint 3]
...

CONTEXT (if needed)
Context:
- [Background information]
- [Related files/dependencies]
- [Current state of system]
...

DELIVERABLES
Deliverables:
1. [Expected output 1]
2. [Expected output 2]
3. [Expected output 3]
...

OUTPUT FORMAT
Output format: [Specify exact format - code blocks, file structure, etc.]

VALIDATION CRITERIA (if needed)
How to verify success:
- [How to check if output is correct]
- [Expected behavior]
- [Quality metrics]
```

---

## How to Use Each Section

### 1. ROLE DEFINITION
This tells the AI what kind of expert it should be. Think of it as setting the context for who's solving the problem.

What to include:
- Specific role (data engineer, backend developer, database architect)
- Area of expertise (SQLite, Python, distributed systems)
- This helps the AI frame its response appropriately

Examples:
```
You are a data generation expert specializing in synthetic dataset creation.
You are a database engineer with expertise in SQLite and data normalization.
You are a senior SQL developer specializing in complex multi-table queries.
```

### 2. TASK STATEMENT
One clear sentence describing what you need. This is your elevator pitch.

Writing tips:
- Start with an action verb (Create, Write, Generate, Design, Build)
- Be specific about what you want
- Keep it focused on the main goal

Examples:
```
Task: Generate 5 CSV files with realistic e-commerce data.
Task: Write a Python script to create a SQLite database and import CSV data.
Task: Design a SQL query that joins multiple tables to analyze sales data.
```

### 3. STEP-BY-STEP REASONING
This is where you guide the AI through the thought process. Breaking things down prevents the model from jumping to conclusions.

How to structure:
- List 5-10 logical steps
- Start with analysis (what needs to be understood)
- Move through planning (how to approach it)
- End with implementation and verification
- Use clear action words (Identify, Determine, Design, Implement)

Example:
```
Think through this step-by-step:
1. Identify the entities needed in an e-commerce system
2. Define relationships between entities
3. Determine appropriate data types for each attribute
4. Design primary and foreign key constraints
5. Generate realistic sample data
6. Ensure referential integrity across all records
```

### 4. REQUIREMENTS
The must-haves for your solution. Be as specific as possible.

What works:
- Use concrete numbers ("50 records" not "some records")
- Specify formats and standards
- List all mandatory features
- Make it measurable

Example:
```
Requirements:
- Create exactly 5 CSV files
- Generate at least 50 records per file
- Use realistic data (proper email formats, valid dates)
- Ensure referential integrity (all foreign keys match)
- Include headers in CSV files
- Use UTF-8 encoding
```

### 5. CONSTRAINTS
The boundaries and rules. This tells the AI what it can't do or must avoid.

Include:
- Technical limitations (no external libraries, specific versions)
- Business rules (validation logic, calculations)
- Quality standards (performance, maintainability)
- What to avoid

Example:
```
Constraints:
- Use Python with sqlite3 library only (no external dependencies)
- Foreign keys must reference existing records
- Prices must be positive numbers
- Email addresses must be unique
- Do not use deprecated SQL syntax
```

### 6. CONTEXT
Background information that helps the AI understand the bigger picture.

Provide:
- Current system state
- Related files or dependencies
- Domain-specific information
- Relevant business logic

Example:
```
Context:
- Database has 5 tables: categories, customers, products, orders, order_items
- Categories table has 10 predefined categories
- Orders span from January to April 2024
- System uses star schema for analytics
```

### 7. DELIVERABLES
Exactly what you expect to receive. Be explicit.

List:
- Each expected output (numbered)
- File names and formats
- Documentation or supporting materials
- Level of completeness needed

Example:
```
Deliverables:
1. Five complete CSV files (categories.csv, customers.csv, products.csv, orders.csv, order_items.csv)
2. One Python script (ingest_data.py) with error handling
3. Documentation file (README.md) with usage instructions
4. SQL verification queries to test data integrity
```

### 8. OUTPUT FORMAT
Tell the AI exactly how to format its response. This prevents confusion about whether you want explanation, code, or both.

Specify:
- Code block languages
- File structure
- Whether to include explanations
- If output should be ready to run

Example:
```
Output format: 
- Provide complete CSV content for each file in separate code blocks
- Label each code block with the filename
- Content should be directly copy-pastable
- Include column headers as first row
```

### 9. VALIDATION CRITERIA
How to check if the output is correct. This helps both you and the AI verify success.

Include:
- Test cases or examples
- Expected behaviors
- Quality metrics
- Pass/fail criteria

Example:
```
Validation criteria:
- All foreign key values must exist in referenced tables
- Row counts match specifications (10, 80, 100, 100, 193)
- No NULL values in required fields
- All prices are positive decimals
- Email format follows pattern: name@domain.com
```

---

## Complete Example: Data Generation Prompt

```markdown
You are a data generation expert specializing in synthetic dataset creation for database applications.

Task: Generate 5 CSV files with realistic e-commerce data for a relational database.

Think through this step-by-step:
1. Identify what tables are needed in an e-commerce database (customers, products, orders, order_items, categories)
2. Define the schema for each table with appropriate columns and data types
3. Determine the relationships between tables (foreign keys)
4. Plan the data generation order to respect foreign key dependencies
5. Generate realistic sample data for each table
6. Ensure all foreign keys reference valid primary keys
7. Verify data integrity across all files

Requirements:
- Create exactly 5 CSV files
- Include these tables: customers, products, categories, orders, order_items
- Generate at least 50-100 rows per file for meaningful queries
- Ensure referential integrity (all foreign keys reference existing primary keys)
- Use realistic data:
  - Proper email formats (name@email.com)
  - Realistic prices ($10-$500 range)
  - Valid dates (2024-01-01 to 2024-12-31)
  - Real city names and addresses
  - Logical product names and categories

Constraints:
- Categories must be created before products (foreign key dependency)
- Customers must exist before orders can reference them
- Orders must exist before order_items can reference them
- Products must exist before order_items can reference them
- Email addresses must be unique per customer
- Order totals should approximately match sum of order items
- Product prices must be positive
- Stock quantities must be non-negative

Context:
- This is for an e-commerce analytics system
- Data will be imported into SQLite database
- Tables follow normalized design (3NF)
- Star schema pattern: fact tables (orders, order_items) and dimension tables (customers, products, categories)

Deliverables:
1. categories.csv - 10 product categories with descriptions
2. customers.csv - 80 customer records with contact information
3. products.csv - 100 products distributed across categories
4. orders.csv - 100 orders placed by customers
5. order_items.csv - 193 line items distributed across orders

Output format: 
Provide complete CSV content for each file that can be directly saved. 
Use this structure for each file:
```csv
filename.csv
column1,column2,column3,...
value1,value2,value3,...
```

Validation criteria:
- All product.category_id values exist in categories.category_id
- All order.customer_id values exist in customers.customer_id
- All order_items.order_id values exist in orders.order_id
- All order_items.product_id values exist in products.product_id
- No duplicate primary keys
- All required fields have values (no empty cells)
```

---

## Complete Example: Database Ingestion Prompt

```markdown
You are a database engineer specializing in SQLite with expertise in data migration and schema design.

Task: Write a complete Python script to create a SQLite database and import CSV data with full error handling.

Think through this step-by-step:
1. Analyze what tables are needed based on the CSV files (customers, products, categories, orders, order_items)
2. Design the database schema with appropriate data types and constraints
3. Define primary keys for each table
4. Define foreign key relationships between tables
5. Write CREATE TABLE statements with all constraints
6. Implement CSV reading functionality
7. Handle the import order (parent tables before child tables)
8. Add comprehensive error handling
9. Implement data verification after import
10. Display summary statistics

Requirements:
- Use Python with sqlite3 library (no external dependencies)
- Create database file named 'ecommerce.db'
- Create tables with proper data types (INTEGER, TEXT, REAL, DATE)
- Define PRIMARY KEY constraints on all tables
- Define FOREIGN KEY constraints to maintain referential integrity
- Import all data from the 5 CSV files in datasets/ folder
- Add error handling for:
  - File not found errors
  - Data type mismatches
  - Constraint violations
  - Foreign key errors
- Print confirmation messages showing row counts after import
- Include detailed comments explaining each step

Constraints:
- Must respect foreign key dependencies during import
- Categories and customers must be imported first (no dependencies)
- Products must be imported after categories
- Orders must be imported after customers
- Order_items must be imported last (depends on both orders and products)
- Cannot use ORMs or external libraries
- Must enable foreign key constraints (PRAGMA foreign_keys = ON)
- Must use transactions for data integrity

Context:
- CSV files are located in datasets/ folder
- Files: categories.csv, customers.csv, products.csv, orders.csv, order_items.csv
- Database schema follows star schema pattern
- Foreign key constraints:
  - products.category_id -> categories.category_id
  - orders.customer_id -> customers.customer_id
  - order_items.order_id -> orders.order_id
  - order_items.product_id -> products.product_id

Deliverables:
1. Complete Python script (ingest_data.py) that can be executed directly
2. EcommerceDBManager class with methods:
   - connect() - establish database connection
   - create_tables() - create all tables
   - import_csv() - import single CSV file
   - import_all_data() - import all files in correct order
   - verify_data() - check data integrity
   - close() - close connection
3. Main function that orchestrates the entire process
4. Comprehensive error messages and logging

The script should:
1. Connect to SQLite database (create if doesn't exist)
2. Enable foreign key constraints
3. Create all tables with proper schema
4. Read each CSV file and insert data
5. Commit changes after each successful import
6. Display summary of imported data with row counts
7. Verify foreign key integrity
8. Display business insights (revenue, top customers, order distribution)

Output: Provide complete, executable Python code in a single file that can be run directly.

Validation criteria:
- Script should run without errors
- Database should contain all 483 records total
- All foreign key constraints should pass validation
- No orphaned records (records with invalid foreign keys)
- All tables should report correct row counts:
  - categories: 10 rows
  - customers: 80 rows
  - products: 100 rows
  - orders: 100 rows
  - order_items: 193 rows
```

---

## Example Prompt for SQL Query 

```markdown
You are a senior SQL analyst specializing in complex queries and business intelligence.

Task: Write a SQL query that joins multiple tables from an e-commerce database and generates comprehensive business insights.

Context: The database has these tables with the following relationships:
- categories (category_id PK, category_name, description)
- products (product_id PK, product_name, category_id FK, price, stock_quantity)
- customers (customer_id PK, name, email, city, state, country)
- orders (order_id PK, customer_id FK, order_date, total_amount, status)
- order_items (order_item_id PK, order_id FK, product_id FK, quantity, unit_price, subtotal)

Relationships:
- products.category_id -> categories.category_id (many-to-one)
- orders.customer_id -> customers.customer_id (many-to-one)
- order_items.order_id -> orders.order_id (many-to-one)
- order_items.product_id -> products.product_id (many-to-one)

Think through this step-by-step:
1. Identify what business question requires joining ALL tables
2. Determine the join relationships (which foreign keys connect tables)
3. Decide on the type of joins needed (INNER, LEFT, RIGHT)
4. Select meaningful columns from each table
5. Add calculated fields (e.g., total_revenue = quantity × unit_price)
6. Include aggregate functions (SUM, COUNT, AVG) for metrics
7. Add GROUP BY clause for aggregations
8. Include WHERE clause for filtering (if needed)
9. Order results in a meaningful way (e.g., by revenue DESC)
10. Add comments explaining the query logic

Requirements:
- The query MUST join at least 4 tables (preferably all 5)
- Use proper JOIN syntax with explicit ON conditions
- Select meaningful columns from each table
- Add at least one calculated field (e.g., line_total = quantity × unit_price)
- Include at least one aggregate function (SUM, COUNT, AVG, MAX, MIN)
- Add GROUP BY if using aggregations
- Include WHERE clause for business logic filtering (optional but recommended)
- Order results logically (usually by revenue or count DESC)
- Format the query with proper indentation for readability
- Add inline comments explaining each section

Constraints:
- Use standard SQL syntax compatible with SQLite
- Do not use proprietary functions or syntax
- Avoid SELECT * (specify columns explicitly)
- Use table aliases for readability (c for customers, o for orders, etc.)
- Ensure column names are unambiguous (use table_alias.column_name)

Example business questions this query could answer:
- What are the total sales by customer and product category?
- Which customers have purchased products from multiple categories?
- What is the revenue breakdown by category and geographic region?
- Who are the top customers by spending in each product category?
- What is the average order value by category and customer location?

Deliverables:
1. Complete SQL query with:
   - Clear JOIN structure showing all table relationships
   - Descriptive column aliases for output
   - Aggregate calculations
   - Appropriate filtering
   - Logical ordering
2. Comments explaining:
   - What business question the query answers
   - What each JOIN accomplishes
   - What each calculated field represents
   - Why specific filters are applied

Output format: 
Provide the complete SQL query in a code block with:
- Proper indentation (2 or 4 spaces per level)
- Table aliases defined clearly
- Comments using -- or /* */ style
- Example: 
```sql
-- Query purpose: Calculate total revenue by customer and category
SELECT 
    c.customer_id,
    c.name AS customer_name,
    ...
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
...
```

