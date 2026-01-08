-- ============================================
-- FlexiMart Data Warehouse - Data Loading
-- ============================================
-- Database: fleximart_dw
-- Purpose: Populate star schema with sample data
-- Author: Student Name
-- Date: January 2026
-- ============================================

USE fleximart_dw;

-- ============================================
-- PART 1: Load Date Dimension (30 dates)
-- ============================================
-- January-February 2024 (60 days total, loading 30 for requirement)
-- Includes both weekdays and weekends
-- ============================================

INSERT INTO dim_date (date_key, full_date, day_of_week, day_of_month, month, month_name, quarter, year, is_weekend) VALUES
-- January 2024 (15 dates)
(20240101, '2024-01-01', 'Monday', 1, 1, 'January', 'Q1', 2024, FALSE),
(20240102, '2024-01-02', 'Tuesday', 2, 1, 'January', 'Q1', 2024, FALSE),
(20240103, '2024-01-03', 'Wednesday', 3, 1, 'January', 'Q1', 2024, FALSE),
(20240104, '2024-01-04', 'Thursday', 4, 1, 'January', 'Q1', 2024, FALSE),
(20240105, '2024-01-05', 'Friday', 5, 1, 'January', 'Q1', 2024, FALSE),
(20240106, '2024-01-06', 'Saturday', 6, 1, 'January', 'Q1', 2024, TRUE),
(20240107, '2024-01-07', 'Sunday', 7, 1, 'January', 'Q1', 2024, TRUE),
(20240108, '2024-01-08', 'Monday', 8, 1, 'January', 'Q1', 2024, FALSE),
(20240109, '2024-01-09', 'Tuesday', 9, 1, 'January', 'Q1', 2024, FALSE),
(20240110, '2024-01-10', 'Wednesday', 10, 1, 'January', 'Q1', 2024, FALSE),
(20240111, '2024-01-11', 'Thursday', 11, 1, 'January', 'Q1', 2024, FALSE),
(20240112, '2024-01-12', 'Friday', 12, 1, 'January', 'Q1', 2024, FALSE),
(20240113, '2024-01-13', 'Saturday', 13, 1, 'January', 'Q1', 2024, TRUE),
(20240114, '2024-01-14', 'Sunday', 14, 1, 'January', 'Q1', 2024, TRUE),
(20240115, '2024-01-15', 'Monday', 15, 1, 'January', 'Q1', 2024, FALSE),

-- February 2024 (15 dates)
(20240201, '2024-02-01', 'Thursday', 1, 2, 'February', 'Q1', 2024, FALSE),
(20240202, '2024-02-02', 'Friday', 2, 2, 'February', 'Q1', 2024, FALSE),
(20240203, '2024-02-03', 'Saturday', 3, 2, 'February', 'Q1', 2024, TRUE),
(20240204, '2024-02-04', 'Sunday', 4, 2, 'February', 'Q1', 2024, TRUE),
(20240205, '2024-02-05', 'Monday', 5, 2, 'February', 'Q1', 2024, FALSE),
(20240206, '2024-02-06', 'Tuesday', 6, 2, 'February', 'Q1', 2024, FALSE),
(20240207, '2024-02-07', 'Wednesday', 7, 2, 'February', 'Q1', 2024, FALSE),
(20240208, '2024-02-08', 'Thursday', 8, 2, 'February', 'Q1', 2024, FALSE),
(20240209, '2024-02-09', 'Friday', 9, 2, 'February', 'Q1', 2024, FALSE),
(20240210, '2024-02-10', 'Saturday', 10, 2, 'February', 'Q1', 2024, TRUE),
(20240211, '2024-02-11', 'Sunday', 11, 2, 'February', 'Q1', 2024, TRUE),
(20240212, '2024-02-12', 'Monday', 12, 2, 'February', 'Q1', 2024, FALSE),
(20240213, '2024-02-13', 'Tuesday', 13, 2, 'February', 'Q1', 2024, FALSE),
(20240214, '2024-02-14', 'Wednesday', 14, 2, 'February', 'Q1', 2024, FALSE),
(20240215, '2024-02-15', 'Thursday', 15, 2, 'February', 'Q1', 2024, FALSE);

-- Verify date dimension load
SELECT 'dim_date loaded' AS status, COUNT(*) AS row_count FROM dim_date;


-- ============================================
-- PART 2: Load Product Dimension (15 products)
-- ============================================
-- 3 Categories: Electronics, Fashion, Groceries
-- Price range: ₹100 to ₹100,000
-- ============================================

INSERT INTO dim_product (product_id, product_name, category, subcategory, unit_price) VALUES
-- Electronics Products (5 products) - High value
('ELEC001', 'Samsung Galaxy S21', 'Electronics', 'Smartphones', 45999.00),
('ELEC002', 'Apple MacBook Pro 14-inch', 'Electronics', 'Laptops', 189999.00),
('ELEC003', 'Dell XPS 15 Laptop', 'Electronics', 'Laptops', 125000.00),
('ELEC004', 'Sony WH-1000XM5 Headphones', 'Electronics', 'Audio', 29990.00),
('ELEC005', 'Samsung 55-inch QLED TV', 'Electronics', 'Televisions', 84999.00),

-- Fashion Products (5 products) - Medium value
('FASH001', 'Levi''s 511 Slim Fit Jeans', 'Fashion', 'Clothing', 3499.00),
('FASH002', 'Nike Air Max 270 Sneakers', 'Fashion', 'Footwear', 12995.00),
('FASH003', 'Adidas Originals T-Shirt', 'Fashion', 'Clothing', 1499.00),
('FASH004', 'Puma RS-X Sneakers', 'Fashion', 'Footwear', 8999.00),
('FASH005', 'H&M Slim Fit Formal Shirt', 'Fashion', 'Clothing', 1999.00),

-- Groceries Products (5 products) - Low value
('GROC001', 'Organic Almonds 500g', 'Groceries', 'Dry Fruits', 899.00),
('GROC002', 'Basmati Rice 5kg', 'Groceries', 'Staples', 650.00),
('GROC003', 'Organic Honey 500g', 'Groceries', 'Organic', 450.00),
('GROC004', 'Extra Virgin Olive Oil 1L', 'Groceries', 'Cooking Oil', 1299.00),
('GROC005', 'Green Tea 100 Bags', 'Groceries', 'Beverages', 399.00);

-- Verify product dimension load
SELECT 'dim_product loaded' AS status, COUNT(*) AS row_count FROM dim_product;
SELECT category, COUNT(*) AS product_count, 
       MIN(unit_price) AS min_price, 
       MAX(unit_price) AS max_price 
FROM dim_product 
GROUP BY category;


-- ============================================
-- PART 3: Load Customer Dimension (12 customers)
-- ============================================
-- 4 Cities: Mumbai, Delhi, Bangalore, Chennai
-- 3 Segments: VIP, Premium, Standard
-- Distributed across cities and segments
-- ============================================

INSERT INTO dim_customer (customer_id, customer_name, city, state, customer_segment) VALUES
-- Mumbai customers (3)
('C001', 'Rahul Sharma', 'Mumbai', 'Maharashtra', 'VIP'),
('C002', 'Priya Patel', 'Mumbai', 'Maharashtra', 'Premium'),
('C003', 'Amit Kumar', 'Mumbai', 'Maharashtra', 'Standard'),

-- Delhi customers (3)
('C004', 'Sneha Reddy', 'Delhi', 'Delhi', 'VIP'),
('C005', 'Vikram Singh', 'Delhi', 'Delhi', 'Premium'),
('C006', 'Anjali Mehta', 'Delhi', 'Delhi', 'Standard'),

-- Bangalore customers (3)
('C007', 'Ravi Verma', 'Bangalore', 'Karnataka', 'VIP'),
('C008', 'Pooja Iyer', 'Bangalore', 'Karnataka', 'Premium'),
('C009', 'Karthik Nair', 'Bangalore', 'Karnataka', 'Standard'),

-- Chennai customers (3)
('C010', 'Deepa Gupta', 'Chennai', 'Tamil Nadu', 'Premium'),
('C011', 'Arjun Rao', 'Chennai', 'Tamil Nadu', 'Standard'),
('C012', 'Lakshmi Krishnan', 'Chennai', 'Tamil Nadu', 'Standard');

-- Verify customer dimension load
SELECT 'dim_customer loaded' AS status, COUNT(*) AS row_count FROM dim_customer;
SELECT city, customer_segment, COUNT(*) AS customer_count 
FROM dim_customer 
GROUP BY city, customer_segment 
ORDER BY city, customer_segment;


-- ============================================
-- PART 4: Load Sales Fact Table (40+ transactions)
-- ============================================
-- Realistic sales patterns:
-- - Higher sales on weekends (Saturday/Sunday)
-- - VIP customers buy more expensive products
-- - Varied quantities (1-5 units typically)
-- - Some discounts on bulk purchases
-- - Mix of categories across different customers
-- ============================================

INSERT INTO fact_sales (date_key, product_key, customer_key, quantity_sold, unit_price, discount_amount, total_amount) VALUES
-- Week 1 - January 2024 (Transactions 1-10)
-- Monday, Jan 1 - Moderate sales
(20240101, 1, 1, 1, 45999.00, 0, 45999.00),              -- VIP Mumbai buys Samsung phone
(20240101, 11, 3, 2, 899.00, 0, 1798.00),               -- Standard Mumbai buys almonds

-- Tuesday, Jan 2
(20240102, 6, 2, 1, 3499.00, 0, 3499.00),               -- Premium Mumbai buys jeans
(20240102, 13, 10, 3, 450.00, 0, 1350.00),              -- Premium Chennai buys honey

-- Wednesday, Jan 3
(20240103, 3, 4, 1, 125000.00, 5000.00, 120000.00),     -- VIP Delhi buys laptop (discount for VIP)
(20240103, 7, 5, 2, 12995.00, 1000.00, 24990.00),       -- Premium Delhi buys sneakers

-- Thursday, Jan 4
(20240104, 12, 6, 5, 650.00, 0, 3250.00),               -- Standard Delhi buys rice
(20240104, 9, 8, 1, 1499.00, 0, 1499.00),               -- Premium Bangalore buys t-shirt

-- Friday, Jan 5 - Higher sales (weekend approaching)
(20240105, 4, 7, 2, 29990.00, 3000.00, 56980.00),       -- VIP Bangalore buys headphones
(20240105, 15, 9, 10, 399.00, 199.00, 3791.00),         -- Standard Bangalore buys tea (bulk discount)

-- Saturday, Jan 6 - WEEKEND - Higher sales volume
(20240106, 2, 1, 1, 189999.00, 10000.00, 179999.00),    -- VIP Mumbai buys MacBook (weekend sale)
(20240106, 5, 4, 1, 84999.00, 5000.00, 79999.00),       -- VIP Delhi buys TV (weekend sale)
(20240106, 7, 2, 1, 12995.00, 0, 12995.00),             -- Premium Mumbai buys sneakers
(20240106, 8, 10, 1, 1499.00, 0, 1499.00),              -- Premium Chennai buys t-shirt
(20240106, 11, 11, 3, 899.00, 0, 2697.00),              -- Standard Chennai buys almonds

-- Sunday, Jan 7 - WEEKEND - High sales volume
(20240107, 1, 7, 2, 45999.00, 5000.00, 86998.00),       -- VIP Bangalore buys 2 phones (weekend bulk)
(20240107, 6, 5, 2, 3499.00, 0, 6998.00),               -- Premium Delhi buys jeans
(20240107, 10, 8, 1, 1999.00, 0, 1999.00),              -- Premium Bangalore buys shirt
(20240107, 14, 12, 2, 1299.00, 0, 2598.00),             -- Standard Chennai buys oil

-- Week 2 - January 2024 (Transactions 20-30)
-- Monday, Jan 8 - Back to moderate
(20240108, 13, 3, 5, 450.00, 100.00, 2150.00),          -- Standard Mumbai buys honey (bulk)
(20240108, 12, 6, 3, 650.00, 0, 1950.00),               -- Standard Delhi buys rice

-- Tuesday, Jan 9
(20240109, 9, 9, 3, 1499.00, 0, 4497.00),               -- Standard Bangalore buys t-shirts
(20240109, 15, 11, 5, 399.00, 0, 1995.00),              -- Standard Chennai buys tea

-- Wednesday, Jan 10
(20240110, 4, 2, 1, 29990.00, 0, 29990.00),             -- Premium Mumbai buys headphones
(20240110, 8, 5, 1, 1499.00, 0, 1499.00),               -- Premium Delhi buys t-shirt

-- Thursday, Jan 11
(20240111, 11, 10, 2, 899.00, 0, 1798.00),              -- Premium Chennai buys almonds
(20240111, 6, 3, 1, 3499.00, 0, 3499.00),               -- Standard Mumbai buys jeans

-- Friday, Jan 12 - Higher sales
(20240112, 3, 4, 1, 125000.00, 8000.00, 117000.00),     -- VIP Delhi buys laptop
(20240112, 14, 8, 3, 1299.00, 0, 3897.00),              -- Premium Bangalore buys oil

-- Saturday, Jan 13 - WEEKEND
(20240113, 5, 1, 1, 84999.00, 0, 84999.00),             -- VIP Mumbai buys TV
(20240113, 7, 7, 2, 12995.00, 1500.00, 24490.00),       -- VIP Bangalore buys sneakers
(20240113, 1, 2, 1, 45999.00, 0, 45999.00),             -- Premium Mumbai buys phone
(20240113, 10, 9, 2, 1999.00, 0, 3998.00),              -- Standard Bangalore buys shirts

-- Sunday, Jan 14 - WEEKEND
(20240114, 2, 4, 1, 189999.00, 15000.00, 174999.00),    -- VIP Delhi buys MacBook (big discount)
(20240114, 4, 10, 1, 29990.00, 2000.00, 27990.00),      -- Premium Chennai buys headphones
(20240114, 9, 6, 2, 1499.00, 0, 2998.00),               -- Standard Delhi buys t-shirts
(20240114, 13, 12, 4, 450.00, 0, 1800.00),              -- Standard Chennai buys honey

-- Monday, Jan 15
(20240115, 12, 11, 4, 650.00, 0, 2600.00),              -- Standard Chennai buys rice
(20240115, 15, 3, 8, 399.00, 159.60, 3032.40),          -- Standard Mumbai buys tea (bulk)

-- February 2024 (Transactions 41-50+)
-- Saturday, Feb 3 - WEEKEND
(20240203, 3, 7, 1, 125000.00, 10000.00, 115000.00),    -- VIP Bangalore buys laptop (weekend sale)
(20240203, 1, 1, 1, 45999.00, 0, 45999.00),             -- VIP Mumbai buys phone
(20240203, 6, 2, 3, 3499.00, 500.00, 9997.00),          -- Premium Mumbai buys jeans (bulk)

-- Sunday, Feb 4 - WEEKEND
(20240204, 5, 4, 1, 84999.00, 5000.00, 79999.00),       -- VIP Delhi buys TV
(20240204, 7, 8, 1, 12995.00, 0, 12995.00),             -- Premium Bangalore buys sneakers
(20240204, 11, 10, 5, 899.00, 199.00, 4296.00),         -- Premium Chennai buys almonds (bulk)

-- Monday, Feb 5
(20240205, 14, 9, 2, 1299.00, 0, 2598.00),              -- Standard Bangalore buys oil
(20240205, 9, 11, 2, 1499.00, 0, 2998.00),              -- Standard Chennai buys t-shirts

-- Saturday, Feb 10 - WEEKEND
(20240210, 2, 7, 1, 189999.00, 12000.00, 177999.00),    -- VIP Bangalore buys MacBook
(20240210, 4, 1, 2, 29990.00, 3000.00, 56980.00),       -- VIP Mumbai buys headphones
(20240210, 10, 5, 3, 1999.00, 0, 5997.00),              -- Premium Delhi buys shirts

-- Sunday, Feb 11 - WEEKEND
(20240211, 1, 4, 2, 45999.00, 4600.00, 87398.00),       -- VIP Delhi buys phones (bulk)
(20240211, 8, 2, 2, 1499.00, 0, 2998.00),               -- Premium Mumbai buys t-shirts
(20240211, 13, 12, 6, 450.00, 0, 2700.00);              -- Standard Chennai buys honey

-- Verify fact table load
SELECT 'fact_sales loaded' AS status, COUNT(*) AS row_count FROM fact_sales;

-- ============================================
-- Data Quality Verification
-- ============================================

-- Check for foreign key integrity
SELECT 'Foreign key check: All sales have valid dates' AS check_name,
       COUNT(*) AS total_sales,
       SUM(CASE WHEN d.date_key IS NULL THEN 1 ELSE 0 END) AS invalid_dates
FROM fact_sales f
LEFT JOIN dim_date d ON f.date_key = d.date_key;

SELECT 'Foreign key check: All sales have valid products' AS check_name,
       COUNT(*) AS total_sales,
       SUM(CASE WHEN p.product_key IS NULL THEN 1 ELSE 0 END) AS invalid_products
FROM fact_sales f
LEFT JOIN dim_product p ON f.product_key = p.product_key;

SELECT 'Foreign key check: All sales have valid customers' AS check_name,
       COUNT(*) AS total_sales,
       SUM(CASE WHEN c.customer_key IS NULL THEN 1 ELSE 0 END) AS invalid_customers
FROM fact_sales f
LEFT JOIN dim_customer c ON f.customer_key = c.customer_key;

-- ============================================
-- Data Distribution Analysis
-- ============================================

-- Sales by day of week (should show higher weekend sales)
SELECT 
    d.day_of_week,
    d.is_weekend,
    COUNT(*) AS transaction_count,
    SUM(f.total_amount) AS total_revenue,
    AVG(f.total_amount) AS avg_transaction_value
FROM fact_sales f
JOIN dim_date d ON f.date_key = d.date_key
GROUP BY d.day_of_week, d.is_weekend, 
         CASE d.day_of_week
             WHEN 'Monday' THEN 1
             WHEN 'Tuesday' THEN 2
             WHEN 'Wednesday' THEN 3
             WHEN 'Thursday' THEN 4
             WHEN 'Friday' THEN 5
             WHEN 'Saturday' THEN 6
             WHEN 'Sunday' THEN 7
         END
ORDER BY CASE d.day_of_week
             WHEN 'Monday' THEN 1
             WHEN 'Tuesday' THEN 2
             WHEN 'Wednesday' THEN 3
             WHEN 'Thursday' THEN 4
             WHEN 'Friday' THEN 5
             WHEN 'Saturday' THEN 6
             WHEN 'Sunday' THEN 7
         END;

-- Sales by category
SELECT 
    p.category,
    COUNT(DISTINCT f.sale_key) AS transaction_count,
    SUM(f.quantity_sold) AS total_units_sold,
    SUM(f.total_amount) AS total_revenue,
    AVG(f.total_amount) AS avg_transaction_value
FROM fact_sales f
JOIN dim_product p ON f.product_key = p.product_key
GROUP BY p.category
ORDER BY total_revenue DESC;

-- Sales by customer segment
SELECT 
    c.customer_segment,
    COUNT(DISTINCT c.customer_key) AS customer_count,
    COUNT(*) AS transaction_count,
    SUM(f.total_amount) AS total_revenue,
    AVG(f.total_amount) AS avg_transaction_value
FROM fact_sales f
JOIN dim_customer c ON f.customer_key = c.customer_key
GROUP BY c.customer_segment
ORDER BY total_revenue DESC;

-- Sales by city
SELECT 
    c.city,
    c.state,
    COUNT(*) AS transaction_count,
    SUM(f.total_amount) AS total_revenue,
    AVG(f.total_amount) AS avg_transaction_value
FROM fact_sales f
JOIN dim_customer c ON f.customer_key = c.customer_key
GROUP BY c.city, c.state
ORDER BY total_revenue DESC;

-- Monthly sales summary
SELECT 
    d.year,
    d.month_name,
    COUNT(*) AS transaction_count,
    SUM(f.total_amount) AS total_revenue,
    SUM(f.discount_amount) AS total_discounts,
    AVG(f.total_amount) AS avg_transaction_value
FROM fact_sales f
JOIN dim_date d ON f.date_key = d.date_key
GROUP BY d.year, d.month, d.month_name
ORDER BY d.year, d.month;

-- ============================================
-- Final Summary Statistics
-- ============================================

SELECT '===========================================' AS separator
UNION ALL SELECT 'DATA WAREHOUSE LOAD SUMMARY'
UNION ALL SELECT '==========================================='
UNION ALL SELECT CONCAT('Date Dimension: ', COUNT(*), ' dates loaded') FROM dim_date
UNION ALL SELECT CONCAT('Product Dimension: ', COUNT(*), ' products loaded') FROM dim_product
UNION ALL SELECT CONCAT('Customer Dimension: ', COUNT(*), ' customers loaded') FROM dim_customer
UNION ALL SELECT CONCAT('Sales Fact Table: ', COUNT(*), ' transactions loaded') FROM fact_sales
UNION ALL SELECT '-------------------------------------------'
UNION ALL SELECT CONCAT('Total Revenue: ₹', FORMAT(SUM(total_amount), 2)) FROM fact_sales
UNION ALL SELECT CONCAT('Total Discounts: ₹', FORMAT(SUM(discount_amount), 2)) FROM fact_sales
UNION ALL SELECT CONCAT('Average Transaction: ₹', FORMAT(AVG(total_amount), 2)) FROM fact_sales
UNION ALL SELECT CONCAT('Total Units Sold: ', FORMAT(SUM(quantity_sold), 0)) FROM fact_sales
UNION ALL SELECT '==========================================='
UNION ALL SELECT 'DATA WAREHOUSE READY FOR ANALYTICS!'
UNION ALL SELECT '===========================================';

-- ============================================
-- End of Data Loading Script
-- ============================================
