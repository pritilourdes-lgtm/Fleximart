-- ============================================
-- FlexiMart Data Warehouse - Schema Creation
-- ============================================
-- Database: fleximart_dw
-- Purpose: Star schema for analytical reporting
-- Author: Student Name
-- Date: January 2026
-- ============================================

-- Create database
CREATE DATABASE IF NOT EXISTS fleximart_dw;
USE fleximart_dw;

-- Drop existing tables if they exist (for clean setup)
DROP TABLE IF EXISTS fact_sales;
DROP TABLE IF EXISTS dim_customer;
DROP TABLE IF EXISTS dim_product;
DROP TABLE IF EXISTS dim_date;

-- ============================================
-- Date Dimension Table
-- ============================================
-- Purpose: Time dimension for temporal analysis
-- Type: Conformed dimension
-- Grain: One row per date
-- ============================================

CREATE TABLE dim_date (
    date_key INT PRIMARY KEY,
    full_date DATE NOT NULL,
    day_of_week VARCHAR(10),
    day_of_month INT,
    month INT,
    month_name VARCHAR(10),
    quarter VARCHAR(2),
    year INT,
    is_weekend BOOLEAN
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Product Dimension Table
-- ============================================
-- Purpose: Product attributes for analysis
-- Type: Slowly Changing Dimension Type 2
-- Grain: One row per product (current version)
-- ============================================

CREATE TABLE dim_product (
    product_key INT PRIMARY KEY AUTO_INCREMENT,
    product_id VARCHAR(20),
    product_name VARCHAR(100),
    category VARCHAR(50),
    subcategory VARCHAR(50),
    unit_price DECIMAL(10,2)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Customer Dimension Table
-- ============================================
-- Purpose: Customer demographics and segmentation
-- Type: Slowly Changing Dimension Type 2
-- Grain: One row per customer (current version)
-- ============================================

CREATE TABLE dim_customer (
    customer_key INT PRIMARY KEY AUTO_INCREMENT,
    customer_id VARCHAR(20),
    customer_name VARCHAR(100),
    city VARCHAR(50),
    state VARCHAR(50),
    customer_segment VARCHAR(20)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Sales Fact Table
-- ============================================
-- Purpose: Sales transaction facts
-- Grain: One row per product per order line item
-- Business Process: Sales transactions
-- ============================================

CREATE TABLE fact_sales (
    sale_key INT PRIMARY KEY AUTO_INCREMENT,
    date_key INT NOT NULL,
    product_key INT NOT NULL,
    customer_key INT NOT NULL,
    quantity_sold INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    discount_amount DECIMAL(10,2) DEFAULT 0,
    total_amount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (date_key) REFERENCES dim_date(date_key),
    FOREIGN KEY (product_key) REFERENCES dim_product(product_key),
    FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Create Indexes for Performance
-- ============================================

-- Fact table indexes (for fast joins and filtering)
CREATE INDEX idx_fact_date ON fact_sales(date_key);
CREATE INDEX idx_fact_product ON fact_sales(product_key);
CREATE INDEX idx_fact_customer ON fact_sales(customer_key);
CREATE INDEX idx_fact_date_product ON fact_sales(date_key, product_key);

-- Dimension table indexes
CREATE INDEX idx_date_year_month ON dim_date(year, month);
CREATE INDEX idx_product_category ON dim_product(category);
CREATE INDEX idx_customer_city ON dim_customer(city);
CREATE INDEX idx_customer_segment ON dim_customer(customer_segment);

-- ============================================
-- Display Table Structures
-- ============================================

DESCRIBE dim_date;
DESCRIBE dim_product;
DESCRIBE dim_customer;
DESCRIBE fact_sales;

-- ============================================
-- Verify Schema Creation
-- ============================================

SELECT 'Schema created successfully!' AS status;
SELECT 'Tables created: 4 (3 dimensions + 1 fact)' AS info;

-- ============================================
-- End of Schema Creation
-- ============================================
