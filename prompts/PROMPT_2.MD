PROMPT-2 

You are a database engineer specializing in SQLite. I have 5 CSV files containing e-commerce data that need to be ingested into a SQLite database.

Task: Write a complete Python script to create a SQLite database and import CSV data.

Think through this step-by-step:
1. First, analyze what tables are needed based on the CSV files (customers, products, categories, orders, order_items)
2. Design the database schema with appropriate data types and constraints
3. Define primary keys and foreign key relationships
4. Write CREATE TABLE statements for each table
5. Write code to read CSV files and INSERT data into tables
6. Add error handling and validation
7. Verify data was imported correctly

Requirements:
- Use Python with sqlite3 library (no external dependencies)
- Create database file named 'ecommerce.db'
- Create tables with proper data types (INTEGER, TEXT, REAL, DATE)
- Define PRIMARY KEY constraints
- Define FOREIGN KEY constraints to maintain referential integrity
- Import all data from the 5 CSV files
- Add error handling for file not found, data type mismatches
- Print confirmation messages showing row counts after import
- Include comments explaining each step

The script should:
1. Connect to SQLite database (create if doesn't exist)
2. Enable foreign key constraints
3. Create all tables with proper schema
4. Read each CSV file and insert data
5. Commit changes
6. Display summary of imported data

Output: Provide complete, executable Python code that can be run directly.