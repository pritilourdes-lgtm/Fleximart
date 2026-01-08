"""
FlexiMart ETL Pipeline
=====================
This script extracts data from raw CSV files, transforms (cleans) the data,
and loads it into a MySQL/PostgreSQL database.

Author: Student
Date: January 2026
"""

import pandas as pd
import re
from datetime import datetime
import logging

# Try to import MySQL connector, but make it optional
try:
    import mysql.connector
    from mysql.connector import Error
    MYSQL_AVAILABLE = True
except ImportError:
    MYSQL_AVAILABLE = False
    logger_temp = logging.getLogger(__name__)
    logger_temp.warning("MySQL connector not installed. Running in demo mode without database loading.")

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# Database configuration
DB_CONFIG = {
    'host': 'localhost',
    'user': 'root',
    'password': '',  # Update this
    'database': 'fleximart'
}

class DataQualityReport:
    """Tracks data quality metrics throughout the ETL process"""
    
    def __init__(self):
        self.metrics = {
            'customers': {
                'records_processed': 0,
                'duplicates_removed': 0,
                'missing_emails': 0,
                'phone_standardized': 0,
                'dates_fixed': 0,
                'records_loaded': 0
            },
            'products': {
                'records_processed': 0,
                'duplicates_removed': 0,
                'missing_prices': 0,
                'missing_stock': 0,
                'categories_standardized': 0,
                'records_loaded': 0
            },
            'sales': {
                'records_processed': 0,
                'duplicates_removed': 0,
                'missing_customer_ids': 0,
                'missing_product_ids': 0,
                'dates_fixed': 0,
                'records_loaded': 0
            }
        }
    
    def generate_report(self, filename='data_quality_report.txt'):
        """Generate and save the data quality report"""
        with open(filename, 'w') as f:
            f.write("=" * 70 + "\n")
            f.write("FLEXIMART ETL PIPELINE - DATA QUALITY REPORT\n")
            f.write("=" * 70 + "\n")
            f.write(f"Generated: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n\n")
            
            for table, metrics in self.metrics.items():
                f.write(f"\n{table.upper()} TABLE\n")
                f.write("-" * 50 + "\n")
                for metric, value in metrics.items():
                    f.write(f"{metric.replace('_', ' ').title()}: {value}\n")
            
            f.write("\n" + "=" * 70 + "\n")
            f.write("ETL PIPELINE COMPLETED SUCCESSFULLY\n")
            f.write("=" * 70 + "\n")
        
        logger.info(f"Data quality report saved to {filename}")

# Initialize report
report = DataQualityReport()

def standardize_phone(phone):
    """
    Standardize phone numbers to format: +91-XXXXXXXXXX
    
    Args:
        phone: Raw phone number string
        
    Returns:
        Standardized phone number or None if invalid
    """
    if pd.isna(phone) or phone == '':
        return None
    
    # Remove all non-digit characters
    digits = re.sub(r'\D', '', str(phone))
    
    # Remove leading 0 if present
    if digits.startswith('0'):
        digits = digits[1:]
    
    # Remove country code if present
    if digits.startswith('91') and len(digits) > 10:
        digits = digits[2:]
    
    # Ensure we have exactly 10 digits
    if len(digits) == 10:
        return f"+91-{digits}"
    
    return None

def standardize_date(date_str):
    """
    Convert various date formats to YYYY-MM-DD
    
    Handles formats:
    - YYYY-MM-DD (standard)
    - DD/MM/YYYY
    - MM-DD-YYYY
    - DD-MM-YYYY
    
    Args:
        date_str: Date string in various formats
        
    Returns:
        Date string in YYYY-MM-DD format or None
    """
    if pd.isna(date_str) or date_str == '':
        return None
    
    date_str = str(date_str).strip()
    
    # Try different date formats
    date_formats = [
        '%Y-%m-%d',      # 2024-01-15
        '%d/%m/%Y',      # 15/01/2024
        '%m-%d-%Y',      # 01-15-2024
        '%d-%m-%Y',      # 15-01-2024
        '%m/%d/%Y',      # 01/15/2024
    ]
    
    for fmt in date_formats:
        try:
            date_obj = datetime.strptime(date_str, fmt)
            return date_obj.strftime('%Y-%m-%d')
        except ValueError:
            continue
    
    logger.warning(f"Could not parse date: {date_str}")
    return None

def standardize_category(category):
    """
    Standardize category names to title case
    
    Args:
        category: Raw category string
        
    Returns:
        Standardized category name
    """
    if pd.isna(category) or category == '':
        return 'Unknown'
    
    # Convert to title case and strip whitespace
    return str(category).strip().title()

def extract_data():
    """
    Extract: Read all three CSV files
    
    Returns:
        Tuple of three DataFrames (customers, products, sales)
    """
    logger.info("=" * 70)
    logger.info("STARTING ETL PIPELINE - EXTRACT PHASE")
    logger.info("=" * 70)
    
    try:
        customers_df = pd.read_csv('../data/customers_raw.csv')
        products_df = pd.read_csv('../data/products_raw.csv')
        sales_df = pd.read_csv('../data/sales_raw.csv')
        
        report.metrics['customers']['records_processed'] = len(customers_df)
        report.metrics['products']['records_processed'] = len(products_df)
        report.metrics['sales']['records_processed'] = len(sales_df)
        
        logger.info(f"Extracted {len(customers_df)} customer records")
        logger.info(f"Extracted {len(products_df)} product records")
        logger.info(f"Extracted {len(sales_df)} sales records")
        
        return customers_df, products_df, sales_df
    
    except Exception as e:
        logger.error(f"Error during extraction: {e}")
        raise

def transform_customers(df):
    """
    Transform: Clean and standardize customer data
    
    Data quality issues handled:
    1. Remove duplicate records
    2. Handle missing emails (drop rows)
    3. Standardize phone formats
    4. Standardize date formats
    5. Strip extra whitespace
    
    Args:
        df: Raw customers DataFrame
        
    Returns:
        Cleaned customers DataFrame
    """
    logger.info("\n" + "-" * 70)
    logger.info("TRANSFORMING CUSTOMERS DATA")
    logger.info("-" * 70)
    
    # Make a copy to avoid modifying original
    df = df.copy()
    
    # 1. Remove duplicates
    initial_count = len(df)
    df = df.drop_duplicates(subset=['customer_id'], keep='first')
    duplicates_removed = initial_count - len(df)
    report.metrics['customers']['duplicates_removed'] = duplicates_removed
    logger.info(f"Removed {duplicates_removed} duplicate customer records")
    
    # 2. Handle missing emails - drop rows without email
    missing_emails = df['email'].isna().sum()
    report.metrics['customers']['missing_emails'] = missing_emails
    logger.info(f"Found {missing_emails} records with missing emails - dropping these rows")
    df = df.dropna(subset=['email'])
    
    # 3. Standardize phone numbers
    df['phone'] = df['phone'].apply(standardize_phone)
    report.metrics['customers']['phone_standardized'] = df['phone'].notna().sum()
    logger.info(f"Standardized {report.metrics['customers']['phone_standardized']} phone numbers")
    
    # 4. Standardize dates
    df['registration_date'] = df['registration_date'].apply(standardize_date)
    report.metrics['customers']['dates_fixed'] = df['registration_date'].notna().sum()
    logger.info(f"Standardized {report.metrics['customers']['dates_fixed']} registration dates")
    
    # 5. Clean text fields - strip whitespace
    df['first_name'] = df['first_name'].str.strip()
    df['last_name'] = df['last_name'].str.strip()
    df['email'] = df['email'].str.strip().str.lower()
    df['city'] = df['city'].str.strip()
    
    logger.info(f"Cleaned data: {len(df)} customer records ready for loading")
    
    return df

def transform_products(df):
    """
    Transform: Clean and standardize product data
    
    Data quality issues handled:
    1. Remove duplicates
    2. Handle missing prices (drop rows or use median)
    3. Handle missing stock (fill with 0)
    4. Standardize category names
    5. Strip extra whitespace
    
    Args:
        df: Raw products DataFrame
        
    Returns:
        Cleaned products DataFrame
    """
    logger.info("\n" + "-" * 70)
    logger.info("TRANSFORMING PRODUCTS DATA")
    logger.info("-" * 70)
    
    df = df.copy()
    
    # 1. Remove duplicates
    initial_count = len(df)
    df = df.drop_duplicates(subset=['product_id'], keep='first')
    duplicates_removed = initial_count - len(df)
    report.metrics['products']['duplicates_removed'] = duplicates_removed
    logger.info(f"Removed {duplicates_removed} duplicate product records")
    
    # 2. Handle missing prices - drop rows (as price is critical)
    missing_prices = df['price'].isna().sum()
    report.metrics['products']['missing_prices'] = missing_prices
    logger.info(f"Found {missing_prices} records with missing prices - dropping these rows")
    df = df.dropna(subset=['price'])
    
    # 3. Handle missing stock - fill with 0 (default value)
    missing_stock = df['stock_quantity'].isna().sum()
    report.metrics['products']['missing_stock'] = missing_stock
    logger.info(f"Found {missing_stock} records with missing stock - filling with 0")
    df['stock_quantity'] = df['stock_quantity'].fillna(0).astype(int)
    
    # 4. Standardize category names
    df['category'] = df['category'].apply(standardize_category)
    report.metrics['products']['categories_standardized'] = len(df)
    logger.info(f"Standardized {len(df)} category names")
    
    # 5. Clean text fields
    df['product_name'] = df['product_name'].str.strip()
    
    # 6. Ensure price is float
    df['price'] = df['price'].astype(float)
    
    logger.info(f"Cleaned data: {len(df)} product records ready for loading")
    
    return df

def transform_sales(df, customers_df, products_df):
    """
    Transform: Clean and standardize sales data
    
    Data quality issues handled:
    1. Remove duplicates
    2. Handle missing customer_ids (drop rows)
    3. Handle missing product_ids (drop rows)
    4. Standardize date formats
    5. Validate foreign keys
    
    Args:
        df: Raw sales DataFrame
        customers_df: Cleaned customers DataFrame
        products_df: Cleaned products DataFrame
        
    Returns:
        Cleaned sales DataFrame
    """
    logger.info("\n" + "-" * 70)
    logger.info("TRANSFORMING SALES DATA")
    logger.info("-" * 70)
    
    df = df.copy()
    
    # 1. Remove duplicates
    initial_count = len(df)
    df = df.drop_duplicates(subset=['transaction_id'], keep='first')
    duplicates_removed = initial_count - len(df)
    report.metrics['sales']['duplicates_removed'] = duplicates_removed
    logger.info(f"Removed {duplicates_removed} duplicate sales records")
    
    # 2. Handle missing customer_ids
    missing_customers = df['customer_id'].isna().sum()
    report.metrics['sales']['missing_customer_ids'] = missing_customers
    logger.info(f"Found {missing_customers} records with missing customer_ids - dropping these rows")
    df = df.dropna(subset=['customer_id'])
    
    # 3. Handle missing product_ids
    missing_products = df['product_id'].isna().sum()
    report.metrics['sales']['missing_product_ids'] = missing_products
    logger.info(f"Found {missing_products} records with missing product_ids - dropping these rows")
    df = df.dropna(subset=['product_id'])
    
    # 4. Standardize dates
    df['transaction_date'] = df['transaction_date'].apply(standardize_date)
    report.metrics['sales']['dates_fixed'] = df['transaction_date'].notna().sum()
    logger.info(f"Standardized {report.metrics['sales']['dates_fixed']} transaction dates")
    
    # 5. Validate foreign keys (optional - can be done in database)
    valid_customers = customers_df['customer_id'].values
    valid_products = products_df['product_id'].values
    
    initial_len = len(df)
    df = df[df['customer_id'].isin(valid_customers)]
    df = df[df['product_id'].isin(valid_products)]
    invalid_fk = initial_len - len(df)
    
    if invalid_fk > 0:
        logger.warning(f"Removed {invalid_fk} records with invalid foreign keys")
    
    # 6. Calculate subtotal for order_items
    df['subtotal'] = df['quantity'] * df['unit_price']
    
    # 7. Clean text fields
    df['status'] = df['status'].str.strip()
    
    logger.info(f"Cleaned data: {len(df)} sales records ready for loading")
    
    return df

def create_database_connection():
    """
    Create connection to MySQL database
    
    Returns:
        MySQL connection object or None if failed
    """
    if not MYSQL_AVAILABLE:
        logger.warning("MySQL connector not available. Running in demo mode.")
        return None
        
    try:
        connection = mysql.connector.connect(**DB_CONFIG)
        if connection.is_connected():
            logger.info("Successfully connected to MySQL database")
            return connection
    except Error as e:
        logger.error(f"Error connecting to MySQL: {e}")
        logger.info("Please ensure MySQL is running and credentials are correct")
        logger.info("To create the database, run: CREATE DATABASE fleximart;")
        return None

def load_customers(df, connection):
    """
    Load: Insert cleaned customer data into database
    
    Args:
        df: Cleaned customers DataFrame
        connection: MySQL connection object
    """
    logger.info("\n" + "-" * 70)
    logger.info("LOADING CUSTOMERS DATA")
    logger.info("-" * 70)
    
    cursor = connection.cursor()
    
    # Map customer_id to auto-increment IDs
    customer_id_map = {}
    
    insert_query = """
    INSERT INTO customers (first_name, last_name, email, phone, city, registration_date)
    VALUES (%s, %s, %s, %s, %s, %s)
    """
    
    loaded_count = 0
    for idx, row in df.iterrows():
        try:
            values = (
                row['first_name'],
                row['last_name'],
                row['email'],
                row['phone'],
                row['city'],
                row['registration_date']
            )
            cursor.execute(insert_query, values)
            
            # Store mapping of old ID to new auto-increment ID
            customer_id_map[row['customer_id']] = cursor.lastrowid
            loaded_count += 1
            
        except Error as e:
            logger.error(f"Error inserting customer {row['customer_id']}: {e}")
    
    connection.commit()
    report.metrics['customers']['records_loaded'] = loaded_count
    logger.info(f"Successfully loaded {loaded_count} customer records")
    
    return customer_id_map

def load_products(df, connection):
    """
    Load: Insert cleaned product data into database
    
    Args:
        df: Cleaned products DataFrame
        connection: MySQL connection object
    """
    logger.info("\n" + "-" * 70)
    logger.info("LOADING PRODUCTS DATA")
    logger.info("-" * 70)
    
    cursor = connection.cursor()
    
    # Map product_id to auto-increment IDs
    product_id_map = {}
    
    insert_query = """
    INSERT INTO products (product_name, category, price, stock_quantity)
    VALUES (%s, %s, %s, %s)
    """
    
    loaded_count = 0
    for idx, row in df.iterrows():
        try:
            values = (
                row['product_name'],
                row['category'],
                float(row['price']),
                int(row['stock_quantity'])
            )
            cursor.execute(insert_query, values)
            
            # Store mapping of old ID to new auto-increment ID
            product_id_map[row['product_id']] = cursor.lastrowid
            loaded_count += 1
            
        except Error as e:
            logger.error(f"Error inserting product {row['product_id']}: {e}")
    
    connection.commit()
    report.metrics['products']['records_loaded'] = loaded_count
    logger.info(f"Successfully loaded {loaded_count} product records")
    
    return product_id_map

def load_sales(df, connection, customer_id_map, product_id_map):
    """
    Load: Insert cleaned sales data into orders and order_items tables
    
    Args:
        df: Cleaned sales DataFrame
        connection: MySQL connection object
        customer_id_map: Mapping of old to new customer IDs
        product_id_map: Mapping of old to new product IDs
    """
    logger.info("\n" + "-" * 70)
    logger.info("LOADING SALES DATA")
    logger.info("-" * 70)
    
    cursor = connection.cursor()
    
    order_insert = """
    INSERT INTO orders (customer_id, order_date, total_amount, status)
    VALUES (%s, %s, %s, %s)
    """
    
    order_item_insert = """
    INSERT INTO order_items (order_id, product_id, quantity, unit_price, subtotal)
    VALUES (%s, %s, %s, %s, %s)
    """
    
    loaded_count = 0
    for idx, row in df.iterrows():
        try:
            # Map old IDs to new IDs
            customer_id = customer_id_map.get(row['customer_id'])
            product_id = product_id_map.get(row['product_id'])
            
            if not customer_id or not product_id:
                logger.warning(f"Skipping transaction {row['transaction_id']}: Invalid foreign key")
                continue
            
            # Insert into orders table
            order_values = (
                customer_id,
                row['transaction_date'],
                row['subtotal'],  # total_amount for this single-item order
                row['status']
            )
            cursor.execute(order_insert, order_values)
            order_id = cursor.lastrowid
            
            # Insert into order_items table
            order_item_values = (
                order_id,
                product_id,
                int(row['quantity']),
                float(row['unit_price']),
                float(row['subtotal'])
            )
            cursor.execute(order_item_insert, order_item_values)
            
            loaded_count += 1
            
        except Error as e:
            logger.error(f"Error inserting sales transaction {row['transaction_id']}: {e}")
    
    connection.commit()
    report.metrics['sales']['records_loaded'] = loaded_count
    logger.info(f"Successfully loaded {loaded_count} sales records")

def main():
    """
    Main ETL Pipeline execution
    """
    try:
        # EXTRACT
        customers_df, products_df, sales_df = extract_data()
        
        # TRANSFORM
        logger.info("\n" + "=" * 70)
        logger.info("STARTING TRANSFORM PHASE")
        logger.info("=" * 70)
        
        customers_clean = transform_customers(customers_df)
        products_clean = transform_products(products_df)
        sales_clean = transform_sales(sales_df, customers_clean, products_clean)
        
        # LOAD
        logger.info("\n" + "=" * 70)
        logger.info("STARTING LOAD PHASE")
        logger.info("=" * 70)
        
        connection = create_database_connection()
        
        if connection:
            customer_id_map = load_customers(customers_clean, connection)
            product_id_map = load_products(products_clean, connection)
            load_sales(sales_clean, connection, customer_id_map, product_id_map)
            
            connection.close()
            logger.info("\n" + "=" * 70)
            logger.info("ETL PIPELINE COMPLETED SUCCESSFULLY")
            logger.info("=" * 70)
        else:
            logger.error("Could not establish database connection. Data not loaded.")
            logger.info("\nTo test without database, the cleaned data is available in DataFrames.")
        
        # Generate data quality report
        report.generate_report('./data_quality_report.txt')
        
    except Exception as e:
        logger.error(f"ETL Pipeline failed: {e}")
        raise

if __name__ == "__main__":
    main()