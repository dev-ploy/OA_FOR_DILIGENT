import sqlite3
import csv
import os
import sys
from pathlib import Path


class EcommerceDBManager:
    def __init__(self, db_name='ecommerce.db', data_folder='datasets'):
        self.db_name = db_name
        self.data_folder = data_folder
        self.connection = None
        self.cursor = None
        
    def connect(self):
        try:
            self.connection = sqlite3.connect(self.db_name)
            self.cursor = self.connection.cursor()
            
            # Enable foreign key constraints (critical for referential integrity)
            self.cursor.execute("PRAGMA foreign_keys = ON;")
            
            print(f"Successfully connected to database: {self.db_name}")
            return True
        except sqlite3.Error as e:
            print(f"Error connecting to database: {e}")
            return False
    
    def create_tables(self):
        try:
            print("\n" + "="*60)
            print("CREATING DATABASE SCHEMA")
            print("="*60)
            print("\n[1/5] Creating 'categories' table...")
            self.cursor.execute("""
                CREATE TABLE IF NOT EXISTS categories (
                    category_id INTEGER PRIMARY KEY,
                    category_name TEXT NOT NULL UNIQUE,
                    description TEXT
                );
            """)
            print("[OK] Categories table created") 
            
            # Table 2: CUSTOMERS (Dimension Table)
            # Primary key: customer_id
            # Unique constraint: email (business rule - one account per email)
            print("\n[2/5] Creating 'customers' table...")
            self.cursor.execute("""
                CREATE TABLE IF NOT EXISTS customers (
                    customer_id INTEGER PRIMARY KEY,
                    name TEXT NOT NULL,
                    email TEXT NOT NULL UNIQUE,
                    phone TEXT,
                    city TEXT,
                    state TEXT,
                    country TEXT,
                    postal_code TEXT,
                    registration_date DATE NOT NULL
                );
            """)
            print("[OK] Customers table created")
            
            # Table 3: PRODUCTS (Dimension Table)
            # Primary key: product_id
            # Foreign key: category_id -> categories(category_id)
            # Constraints: price > 0, stock_quantity >= 0
            print("\n[3/5] Creating 'products' table...")
            self.cursor.execute("""
                CREATE TABLE IF NOT EXISTS products (
                    product_id INTEGER PRIMARY KEY,
                    product_name TEXT NOT NULL,
                    category_id INTEGER NOT NULL,
                    price REAL NOT NULL CHECK (price > 0),
                    stock_quantity INTEGER NOT NULL CHECK (stock_quantity >= 0),
                    supplier TEXT,
                    description TEXT,
                    FOREIGN KEY (category_id) REFERENCES categories(category_id)
                        ON DELETE RESTRICT
                        ON UPDATE CASCADE
                );
            """)
            print("[OK] Products table created")
            
            # Table 4: ORDERS (Fact Table)
            # Primary key: order_id
            # Foreign key: customer_id -> customers(customer_id)
            # Constraints: total_amount >= 0, status in allowed values
            print("\n[4/5] Creating 'orders' table...")
            self.cursor.execute("""
                CREATE TABLE IF NOT EXISTS orders (
                    order_id INTEGER PRIMARY KEY,
                    customer_id INTEGER NOT NULL,
                    order_date DATE NOT NULL,
                    total_amount REAL NOT NULL CHECK (total_amount >= 0),
                    status TEXT NOT NULL CHECK (status IN ('Processing', 'Shipped', 'Delivered', 'Cancelled')),
                    payment_method TEXT NOT NULL,
                    shipping_address TEXT NOT NULL,
                    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
                        ON DELETE RESTRICT
                        ON UPDATE CASCADE
                );
            """)
            print("[OK] Orders table created")
            
            # Table 5: ORDER_ITEMS (Fact/Bridge Table)
            # Primary key: order_item_id
            # Foreign keys: 
            #   - order_id -> orders(order_id) [CASCADE DELETE]
            #   - product_id -> products(product_id) [RESTRICT DELETE]
            # Constraints: quantity > 0, unit_price > 0, subtotal >= 0
            print("\n[5/5] Creating 'order_items' table...")
            self.cursor.execute("""
                CREATE TABLE IF NOT EXISTS order_items (
                    order_item_id INTEGER PRIMARY KEY,
                    order_id INTEGER NOT NULL,
                    product_id INTEGER NOT NULL,
                    quantity INTEGER NOT NULL CHECK (quantity > 0),
                    unit_price REAL NOT NULL CHECK (unit_price > 0),
                    subtotal REAL NOT NULL CHECK (subtotal >= 0),
                    FOREIGN KEY (order_id) REFERENCES orders(order_id)
                        ON DELETE CASCADE
                        ON UPDATE CASCADE,
                    FOREIGN KEY (product_id) REFERENCES products(product_id)
                        ON DELETE RESTRICT
                        ON UPDATE CASCADE
                );
            """)
            print("[OK] Order_items table created")
            
            # Commit schema changes
            self.connection.commit()
            print("\n[OK] All tables created successfully")
            print("[OK] Foreign key constraints enabled")
            
            return True
            
        except sqlite3.Error as e:
            print(f"\n[ERROR] Failed to create tables: {e}")
            return False
    
    def import_csv(self, table_name, csv_file, skip_header=True):
        """
        Import data from CSV file into specified table
        
        Args:
            table_name: Name of the table to import into
            csv_file: Path to CSV file
            skip_header: Whether to skip the first row (header)
            
        Returns:
            Number of rows imported, or -1 on error
        """
        csv_path = os.path.join(self.data_folder, csv_file)
        
        # Check if file exists
        if not os.path.exists(csv_path):
            print(f"[ERROR] File not found: {csv_path}")
            return -1
        
        try:
            with open(csv_path, 'r', encoding='utf-8') as file:
                csv_reader = csv.reader(file)
                
                # Skip header row if specified
                if skip_header:
                    next(csv_reader)
                
                # Count rows and prepare data
                rows = list(csv_reader)
                row_count = len(rows)
                
                if row_count == 0:
                    print(f"[WARNING] No data found in {csv_file}")
                    return 0
                
                # Prepare INSERT statement with placeholders
                # Number of placeholders = number of columns
                num_columns = len(rows[0])
                placeholders = ','.join(['?' for _ in range(num_columns)])
                insert_query = f"INSERT INTO {table_name} VALUES ({placeholders})"
                
                # Insert all rows
                self.cursor.executemany(insert_query, rows)
                self.connection.commit()
                
                return row_count
                
        except FileNotFoundError:
            print(f"[ERROR] File not found: {csv_path}")
            return -1
        except csv.Error as e:
            print(f"[ERROR] CSV parsing error in {csv_file}: {e}")
            return -1
        except sqlite3.IntegrityError as e:
            print(f"[ERROR] Data integrity violation in {csv_file}: {e}")
            print("  Possible causes:")
            print("  - Duplicate primary keys")
            print("  - Foreign key constraint violations")
            print("  - CHECK constraint violations")
            return -1
        except sqlite3.Error as e:
            print(f"[ERROR] Database error importing {csv_file}: {e}")
            return -1
        except Exception as e:
            print(f"[ERROR] Unexpected error importing {csv_file}: {e}")
            return -1
    
    def import_all_data(self):
        """Import data from all CSV files in correct order (respecting foreign keys)"""
        
        print("\n" + "="*60)
        print("IMPORTING DATA FROM CSV FILES")
        print("="*60)
        
        # Import order is critical due to foreign key constraints
        # Must import parent tables before child tables
        
        import_sequence = [
            # Step 1: Independent tables (no foreign keys)
            ('categories', 'categories.csv', 'Dimension table - Product categories'),
            ('customers', 'customers.csv', 'Dimension table - Customer master data'),
            
            # Step 2: Tables with one foreign key dependency
            ('products', 'products.csv', 'Dimension table - Product catalog (references categories)'),
            ('orders', 'orders.csv', 'Fact table - Order headers (references customers)'),
            
            # Step 3: Tables with multiple foreign key dependencies
            ('order_items', 'order_items.csv', 'Fact table - Order line items (references orders & products)'),
        ]
        
        total_rows = 0
        import_results = []
        
        for table_name, csv_file, description in import_sequence:
            print(f"\n[{import_sequence.index((table_name, csv_file, description)) + 1}/5] Importing {table_name}...")
            print(f"    Description: {description}")
            print(f"    Source file: {csv_file}")
            
            rows_imported = self.import_csv(table_name, csv_file)
            
            if rows_imported >= 0:
                print(f"[OK] Successfully imported {rows_imported} rows into '{table_name}'")
                total_rows += rows_imported
                import_results.append((table_name, rows_imported, 'Success'))
            else:
                print(f"[FAILED] Could not import data into '{table_name}'")
                import_results.append((table_name, 0, 'Failed'))
        
        return total_rows, import_results
    
    def verify_data(self):
        """Verify data integrity and display summary statistics"""
        
        print("\n" + "="*60)
        print("DATA VERIFICATION & STATISTICS")
        print("="*60)
        
        try:
            # Check row counts for all tables
            tables = ['categories', 'customers', 'products', 'orders', 'order_items']
            
            print("\nTable Row Counts:")
            print("-" * 40)
            for table in tables:
                self.cursor.execute(f"SELECT COUNT(*) FROM {table}")
                count = self.cursor.fetchone()[0]
                print(f"  {table:20} : {count:6,} rows")
            
            # Verify foreign key relationships
            print("\nForeign Key Integrity Checks:")
            print("-" * 40)
            
            # Check 1: All products reference valid categories
            self.cursor.execute("""
                SELECT COUNT(*) FROM products p
                LEFT JOIN categories c ON p.category_id = c.category_id
                WHERE c.category_id IS NULL
            """)
            orphaned_products = self.cursor.fetchone()[0]
            if orphaned_products == 0:
                print("  [PASS] All products have valid category references")
            else:
                print(f"  [FAIL] Found {orphaned_products} products with invalid categories")
            
            # Check 2: All orders reference valid customers
            self.cursor.execute("""
                SELECT COUNT(*) FROM orders o
                LEFT JOIN customers c ON o.customer_id = c.customer_id
                WHERE c.customer_id IS NULL
            """)
            orphaned_orders = self.cursor.fetchone()[0]
            if orphaned_orders == 0:
                print("  [PASS] All orders have valid customer references")
            else:
                print(f"  [FAIL] Found {orphaned_orders} orders with invalid customers")
            
            # Check 3: All order_items reference valid orders
            self.cursor.execute("""
                SELECT COUNT(*) FROM order_items oi
                LEFT JOIN orders o ON oi.order_id = o.order_id
                WHERE o.order_id IS NULL
            """)
            orphaned_items_orders = self.cursor.fetchone()[0]
            if orphaned_items_orders == 0:
                print("  [PASS] All order items have valid order references")
            else:
                print(f"  [FAIL] Found {orphaned_items_orders} items with invalid orders")
            
            # Check 4: All order_items reference valid products
            self.cursor.execute("""
                SELECT COUNT(*) FROM order_items oi
                LEFT JOIN products p ON oi.product_id = p.product_id
                WHERE p.product_id IS NULL
            """)
            orphaned_items_products = self.cursor.fetchone()[0]
            if orphaned_items_products == 0:
                print("  [PASS] All order items have valid product references")
            else:
                print(f"  [FAIL] Found {orphaned_items_products} items with invalid products")
            
            # Business insights
            print("\nBusiness Insights:")
            print("-" * 40)
            
            # Total revenue
            self.cursor.execute("SELECT SUM(total_amount) FROM orders")
            total_revenue = self.cursor.fetchone()[0] or 0
            print(f"  Total Revenue: ${total_revenue:,.2f}")
            
            # Average order value
            self.cursor.execute("SELECT AVG(total_amount) FROM orders")
            avg_order = self.cursor.fetchone()[0] or 0
            print(f"  Average Order Value: ${avg_order:,.2f}")
            
            # Most popular category
            self.cursor.execute("""
                SELECT c.category_name, COUNT(DISTINCT oi.order_item_id) as items_sold
                FROM order_items oi
                JOIN products p ON oi.product_id = p.product_id
                JOIN categories c ON p.category_id = c.category_id
                GROUP BY c.category_name
                ORDER BY items_sold DESC
                LIMIT 1
            """)
            result = self.cursor.fetchone()
            if result:
                print(f"  Most Popular Category: {result[0]} ({result[1]} items sold)")
            
            # Order status distribution
            print("\nOrder Status Distribution:")
            self.cursor.execute("""
                SELECT status, COUNT(*) as count, 
                       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders), 1) as percentage
                FROM orders
                GROUP BY status
                ORDER BY count DESC
            """)
            for row in self.cursor.fetchall():
                print(f"  {row[0]:15} : {row[1]:3} orders ({row[2]}%)")
            
            # Top 5 customers by order count
            print("\nTop 5 Customers (by order count):")
            self.cursor.execute("""
                SELECT c.name, c.city, COUNT(o.order_id) as order_count, 
                       SUM(o.total_amount) as total_spent
                FROM customers c
                JOIN orders o ON c.customer_id = o.customer_id
                GROUP BY c.customer_id
                ORDER BY order_count DESC, total_spent DESC
                LIMIT 5
            """)
            for idx, row in enumerate(self.cursor.fetchall(), 1):
                print(f"  {idx}. {row[0]:20} ({row[1]:15}) - {row[2]} orders, ${row[3]:,.2f}")
            
            return True
            
        except sqlite3.Error as e:
            print(f"\n[ERROR] Verification failed: {e}")
            return False
    
    def close(self):
        """Close database connection"""
        if self.connection:
            self.connection.close()
            print(f"\n[OK] Database connection closed")


def main():
    """Main execution function"""
    
    print("\n" + "="*60)
    print("E-COMMERCE DATABASE INGESTION SCRIPT")
    print("="*60)
    print("This script will:")
    print("  1. Create SQLite database 'ecommerce.db'")
    print("  2. Create tables with proper schema")
    print("  3. Import data from CSV files")
    print("  4. Verify data integrity")
    print("="*60)
    
    # Initialize database manager
    # Save database in DB/ folder to keep things organized
    db_path = os.path.join('DB', 'ecommerce.db')
    db_manager = EcommerceDBManager(db_name=db_path, data_folder='datasets')
    
    # Step 1: Connect to database
    if not db_manager.connect():
        print("\n[FAILED] Could not connect to database. Exiting.")
        sys.exit(1)
    
    # Step 2: Create tables
    if not db_manager.create_tables():
        print("\n[FAILED] Could not create tables. Exiting.")
        db_manager.close()
        sys.exit(1)
    
    # Step 3: Import data
    total_rows, import_results = db_manager.import_all_data()
    
    # Step 4: Display import summary
    print("\n" + "="*60)
    print("IMPORT SUMMARY")
    print("="*60)
    print(f"\nTotal rows imported: {total_rows:,}")
    print("\nDetailed results:")
    for table, count, status in import_results:
        status_symbol = "[OK]" if status == "Success" else "[FAILED]"
        print(f"  {status_symbol} {table:20} : {count:6,} rows - {status}")
    
    # Step 5: Verify data integrity
    db_manager.verify_data()
    
    # Step 6: Close connection
    db_manager.close()
    
    print("\n" + "="*60)
    print("DATABASE INGESTION COMPLETED SUCCESSFULLY")
    print("="*60)
    print(f"\nDatabase file created: {db_manager.db_name}")
    print("You can now query the database using SQLite tools or Python sqlite3 module")
    print("\nExample query:")
    print(f"  sqlite3 {db_manager.db_name} \"SELECT * FROM products LIMIT 5;\"")
    print("="*60 + "\n")


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print("\n\n[WARNING] Script interrupted by user")
        sys.exit(0)
    except Exception as e:
        print(f"\n[ERROR] Unexpected error: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)
