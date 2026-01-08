# Part 1: Database Design and ETL Pipeline

## Overview
This part implements a complete ETL (Extract, Transform, Load) pipeline for FlexiMart's e-commerce data, handling data quality issues and loading clean data into a relational database.

## Files Included

### 1. `etl_pipeline.py`
Main ETL script that performs:
- **Extract**: Reads three CSV files (customers, products, sales)
- **Transform**: Cleans and standardizes data
- **Load**: Inserts data into MySQL database

### 2. `data_quality_report.txt`
Generated report showing:
- Number of records processed per file
- Duplicates removed
- Missing values handled
- Records successfully loaded

### 3. `database_schema.sql`
SQL script to create the database schema with four tables:
- `customers`: Customer information
- `products`: Product catalog
- `orders`: Order headers
- `order_items`: Individual items per order

### 4. `requirements.txt`
Python dependencies needed to run the ETL pipeline

## Data Quality Issues Handled

### Customers Data (customers_raw.csv)
- ✅ **1 duplicate record** removed (C001)
- ✅ **5 missing emails** - rows dropped (cannot have customer without email)
- ✅ **Phone formats standardized** to `+91-XXXXXXXXXX` format
  - Removed leading zeros
  - Removed country code prefix if present
  - Added standard +91 prefix
- ✅ **Date formats standardized** to `YYYY-MM-DD`
  - Handled DD/MM/YYYY, MM-DD-YYYY formats
- ✅ **Text fields cleaned** (whitespace trimmed, email lowercase)

**Result**: 26 records → 20 clean records

### Products Data (products_raw.csv)
- ✅ **3 missing prices** - rows dropped (price is critical field)
- ✅ **1 missing stock** - filled with 0 (default value)
- ✅ **Category names standardized** to Title Case
  - "electronics", "ELECTRONICS" → "Electronics"
  - "fashion", "FASHION" → "Fashion"
  - "groceries" → "Groceries"
- ✅ **Product names cleaned** (whitespace trimmed)

**Result**: 20 records → 17 clean records

### Sales Data (sales_raw.csv)
- ✅ **1 duplicate transaction** removed (T001)
- ✅ **3 missing customer_ids** - rows dropped
- ✅ **2 missing product_ids** - rows dropped
- ✅ **Date formats standardized** to `YYYY-MM-DD`
- ✅ **Foreign key validation** - removed 10 records with invalid references
- ✅ **Subtotal calculated** (quantity × unit_price)

**Result**: 41 records → 25 clean records

## Setup Instructions

### Prerequisites
- Python 3.8+
- MySQL 8.0+ or PostgreSQL 14+

### Installation Steps

1. **Install Python dependencies**:
```bash
pip install -r requirements.txt
```

2. **Create the database**:
```bash
# For MySQL:
mysql -u root -p < database_schema.sql

# Or manually:
mysql -u root -p
CREATE DATABASE fleximart;
USE fleximart;
SOURCE database_schema.sql;
```

3. **Update database credentials** in `etl_pipeline.py`:
```python
DB_CONFIG = {
    'host': 'localhost',
    'user': 'your_username',
    'password': 'your_password',
    'database': 'fleximart'
}
```

4. **Run the ETL pipeline**:
```bash
python etl_pipeline.py
```

## ETL Pipeline Architecture

### Extract Phase
```
customers_raw.csv  ─┐
products_raw.csv   ─┤──→ pandas.read_csv()
sales_raw.csv      ─┘
```

### Transform Phase
```
Raw Data → Duplicate Removal → Missing Value Handling → 
Format Standardization → Validation → Clean Data
```

**Transformation Rules**:
1. **Duplicates**: Keep first occurrence, remove rest
2. **Missing Critical Fields**: Drop rows (email, price, customer_id, product_id)
3. **Missing Non-Critical Fields**: Fill with defaults (stock=0, phone=NULL)
4. **Phone Format**: Extract 10 digits, add +91 prefix
5. **Dates**: Parse multiple formats, output YYYY-MM-DD
6. **Categories**: Convert to Title Case
7. **Foreign Keys**: Validate against cleaned reference tables

### Load Phase
```
Clean Data → MySQL Connection → INSERT statements → 
Auto-increment ID Mapping → Commit Transaction
```

**ID Mapping Strategy**:
- Original IDs (C001, P001, T001) are replaced with auto-increment integers
- Mapping dictionary maintained to update foreign keys in sales data
- Sales data split into `orders` and `order_items` tables

## Database Schema

### Entity-Relationship Structure

```
customers (1) ──< (M) orders (1) ──< (M) order_items >── (M) products
```

### Table Descriptions

**customers**
- Primary Key: `customer_id` (auto-increment)
- Unique Constraint: `email`
- Purpose: Store customer master data

**products**
- Primary Key: `product_id` (auto-increment)
- Purpose: Store product catalog
- Indexed: `category`, `price`

**orders**
- Primary Key: `order_id` (auto-increment)
- Foreign Key: `customer_id` → `customers`
- Purpose: Store order header information
- Indexed: `customer_id`, `order_date`, `status`

**order_items**
- Primary Key: `order_item_id` (auto-increment)
- Foreign Keys: 
  - `order_id` → `orders` (CASCADE DELETE)
  - `product_id` → `products` (RESTRICT DELETE)
- Purpose: Store line items for each order
- Indexed: `order_id`, `product_id`

## Error Handling

The ETL pipeline includes comprehensive error handling:

1. **File Reading Errors**: Logged with stack trace
2. **Data Type Errors**: Caught and logged per record
3. **Database Connection Errors**: Graceful failure with instructions
4. **Foreign Key Violations**: Validated before insertion
5. **Duplicate Key Errors**: Caught and logged (shouldn't occur after dedup)

## Logging

The pipeline uses Python's logging module:
- **Level**: INFO
- **Format**: `timestamp - level - message`
- **Output**: Console (stdout)

Sample log output:
```
2026-01-08 16:22:50 - INFO - STARTING ETL PIPELINE - EXTRACT PHASE
2026-01-08 16:22:50 - INFO - Extracted 26 customer records
2026-01-08 16:22:50 - INFO - Removed 1 duplicate customer records
2026-01-08 16:22:50 - INFO - Successfully loaded 20 customer records
```

## Validation & Testing

### Test Scenarios Covered
1. ✅ Duplicate records are removed
2. ✅ Missing emails cause row deletion
3. ✅ Phone numbers standardized correctly
4. ✅ All date formats parsed correctly
5. ✅ Categories standardized to Title Case
6. ✅ Missing prices cause row deletion
7. ✅ Missing stock filled with 0
8. ✅ Foreign keys validated
9. ✅ Subtotals calculated correctly

### Sample Test Queries
```sql
-- Verify customer data loaded
SELECT COUNT(*) FROM customers;  -- Should be 20

-- Verify products loaded
SELECT COUNT(*) FROM products;   -- Should be 17

-- Verify orders loaded
SELECT COUNT(*) FROM orders;     -- Should be 25

-- Check phone format standardization
SELECT phone FROM customers LIMIT 5;
-- All should show: +91-XXXXXXXXXX

-- Check category standardization
SELECT DISTINCT category FROM products;
-- Should show: Electronics, Fashion, Groceries
```

## Performance Considerations

- **Batch Processing**: Each table loaded in a single transaction
- **Indexing**: Foreign keys and frequently queried columns indexed
- **Data Types**: Appropriate types chosen (DECIMAL for money, INT for IDs)
- **Constraints**: Foreign keys enforce referential integrity

## Future Enhancements

1. **Incremental Loading**: Support for updating existing records
2. **Data Versioning**: Track changes over time
3. **Parallel Processing**: Use multiprocessing for large datasets
4. **Data Validation Rules**: More sophisticated validation logic
5. **Audit Trail**: Log all transformations and rejections
6. **Configuration File**: Externalize DB credentials and rules

## Troubleshooting

### Common Issues

**Issue**: `ModuleNotFoundError: No module named 'mysql'`
- **Solution**: Run `pip install mysql-connector-python`

**Issue**: `Access denied for user 'root'@'localhost'`
- **Solution**: Update DB_CONFIG with correct credentials

**Issue**: `Can't connect to MySQL server`
- **Solution**: Ensure MySQL is running (`sudo service mysql start`)

**Issue**: `Unknown database 'fleximart'`
- **Solution**: Run `CREATE DATABASE fleximart;` first

## Contact
For questions or issues, please contact the development team.