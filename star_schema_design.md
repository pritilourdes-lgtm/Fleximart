# FlexiMart Data Warehouse - Star Schema Design Documentation

**Project:** FlexiMart Data Warehouse  
**Author:** Student Name  
**Date:** January 2026  
**Version:** 1.0  
**Purpose:** Analytical reporting and business intelligence for sales analysis  

---

## Table of Contents
1. [Schema Overview](#section-1-schema-overview)
2. [Design Decisions](#section-2-design-decisions)
3. [Sample Data Flow](#section-3-sample-data-flow)
4. [Implementation Notes](#implementation-notes)

---

## Section 1: Schema Overview (4 marks)

### Star Schema Architecture

The FlexiMart data warehouse follows a classic **star schema** design with one central fact table surrounded by three dimension tables. This denormalized structure optimizes query performance for analytical workloads and provides intuitive navigation for business users.

```
         dim_customer
              |
              |
dim_date ----fact_sales---- dim_product
```

---

### FACT TABLE: fact_sales

**Purpose:** Central fact table storing measurable sales transaction metrics

**Grain:** One row per product per order line item (transaction line-item level)

**Business Process:** Sales transactions from FlexiMart e-commerce platform

**Table Type:** Transaction fact table (captures business events as they occur)

**Measures (Numeric Facts):**

- **quantity_sold** (INT, NOT NULL)
  - Number of units sold in this transaction line item
  - Additive measure: Can be summed across all dimensions
  - Business use: Inventory planning, demand forecasting
  - Example: 2 (units of laptop sold)

- **unit_price** (DECIMAL(10,2), NOT NULL)
  - Price per unit at the time of sale
  - Semi-additive measure: Cannot be summed, but can be averaged
  - Business use: Historical pricing analysis, revenue per unit trends
  - Captures pricing at transaction time (not current price)
  - Example: 50000.00 (rupees per laptop)

- **discount_amount** (DECIMAL(10,2), DEFAULT 0)
  - Total discount applied to this line item
  - Additive measure: Can be summed across dimensions
  - Business use: Promotional effectiveness, margin analysis
  - Example: 5000.00 (10% discount on order)

- **total_amount** (DECIMAL(10,2), NOT NULL)
  - Final amount for this line item after discounts
  - Calculation: (quantity_sold × unit_price) - discount_amount
  - Additive measure: Primary revenue metric
  - Business use: Revenue reporting, KPI tracking
  - Example: 95000.00 (2 laptops × 50000 - 5000)

**Foreign Keys (Dimension References):**

- **date_key** (INT, NOT NULL)
  - Links to dim_date.date_key
  - Represents when the transaction occurred
  - Format: YYYYMMDD (e.g., 20240115 for Jan 15, 2024)
  - Enables time-based analysis and trending

- **product_key** (INT, NOT NULL)
  - Links to dim_product.product_key
  - Identifies which product was sold
  - Surrogate key for product dimension
  - Enables product performance analysis

- **customer_key** (INT, NOT NULL)
  - Links to dim_customer.customer_key
  - Identifies who made the purchase
  - Surrogate key for customer dimension
  - Enables customer segmentation analysis

**Primary Key:**
- **sale_key** (INT, PRIMARY KEY, AUTO_INCREMENT)
  - Surrogate key for each fact record
  - Ensures unique identification of each transaction line item
  - Simplifies updates and maintenance

**Table Characteristics:**
- **Size:** Millions to billions of rows (grows continuously)
- **Update frequency:** Append-only (insert new transactions daily)
- **Query pattern:** Aggregations and summaries
- **Indexes:** Foreign keys (date, product, customer) for JOIN performance

---

### DIMENSION TABLE: dim_date

**Purpose:** Time dimension providing calendar attributes for temporal analysis

**Type:** Conformed dimension (can be reused across multiple fact tables)

**Cardinality:** One row per date (typically 10-20 years of dates pre-loaded)

**Attributes:**

- **date_key** (INT, PRIMARY KEY)
  - Surrogate key in YYYYMMDD format
  - Example: 20240115 represents January 15, 2024
  - Integer type for performance (faster than date JOINs)
  - Range: 20230101 to 20301231 (8 years pre-loaded)

- **full_date** (DATE, NOT NULL, UNIQUE)
  - Complete calendar date
  - Example: 2024-01-15
  - Natural key alternative to date_key
  - Used for date range filtering

- **day_of_week** (VARCHAR(10), NOT NULL)
  - Name of weekday
  - Values: Monday, Tuesday, Wednesday, Thursday, Friday, Saturday, Sunday
  - Business use: Weekday vs weekend analysis
  - Example: Monday

- **day_of_month** (INT, NOT NULL)
  - Day number within month
  - Range: 1-31
  - Business use: Monthly patterns (e.g., payday analysis)
  - Example: 15

- **day_of_year** (INT, NOT NULL)
  - Day number within year
  - Range: 1-366 (accounting for leap years)
  - Business use: Year-over-year comparisons
  - Example: 15 (15th day of 2024)

- **week_of_year** (INT, NOT NULL)
  - ISO week number
  - Range: 1-53
  - Business use: Weekly sales reports
  - Example: 3 (third week of 2024)

- **month** (INT, NOT NULL)
  - Month number
  - Range: 1-12
  - Business use: Monthly aggregations
  - Example: 1 (January)

- **month_name** (VARCHAR(10), NOT NULL)
  - Full month name
  - Values: January, February, ..., December
  - Business use: Human-readable reporting
  - Example: January

- **quarter** (VARCHAR(2), NOT NULL)
  - Fiscal quarter
  - Values: Q1, Q2, Q3, Q4
  - Business use: Quarterly performance reviews
  - Example: Q1 (January-March)

- **year** (INT, NOT NULL)
  - Four-digit year
  - Range: 2023-2030
  - Business use: Year-over-year trends
  - Example: 2024

- **is_weekend** (BOOLEAN, NOT NULL)
  - Weekend indicator
  - Values: TRUE (Saturday/Sunday), FALSE (Monday-Friday)
  - Business use: Weekend vs weekday sales comparison
  - Example: FALSE (Monday is not a weekend)

- **is_holiday** (BOOLEAN, DEFAULT FALSE)
  - Holiday indicator
  - Values: TRUE (public holiday), FALSE (regular day)
  - Business use: Holiday sales analysis
  - Example: FALSE (January 15 is not a holiday)

- **fiscal_period** (VARCHAR(10))
  - Fiscal period code for financial reporting
  - Example: FY2024-P01 (Fiscal Year 2024, Period 01)
  - Business use: Aligning with financial calendars

**Table Characteristics:**
- **Size:** ~10,000 rows (30 years of dates)
- **Update frequency:** Static (pre-loaded, rarely updated)
- **Query pattern:** Filtering and grouping by time attributes
- **Special feature:** Slowly changing dimension Type 0 (never changes)

---

### DIMENSION TABLE: dim_product

**Purpose:** Product dimension providing descriptive attributes about products sold

**Type:** Slowly Changing Dimension Type 2 (tracks historical changes)

**Cardinality:** One row per product per version (100-10,000 rows)

**Attributes:**

- **product_key** (INT, PRIMARY KEY, AUTO_INCREMENT)
  - Surrogate key for product dimension
  - Unique identifier that never changes
  - Enables tracking product attribute changes over time
  - Example: 5

- **product_id** (VARCHAR(20), NOT NULL)
  - Business/natural key from source system
  - Original product identifier (e.g., "P001", "ELEC001")
  - May have multiple product_key values if product changes
  - Example: "P001"

- **product_name** (VARCHAR(100), NOT NULL)
  - Full descriptive product name
  - Example: "Dell XPS 15 Laptop"
  - Business use: Product-level reporting

- **category** (VARCHAR(50), NOT NULL)
  - High-level product category
  - Values: Electronics, Fashion, Groceries, Home, Sports
  - Enables category-level roll-up analysis
  - Example: "Electronics"

- **subcategory** (VARCHAR(50))
  - Detailed product classification
  - Values: Laptops, Smartphones, Shoes, Clothing, etc.
  - Enables drill-down from category to subcategory
  - Example: "Laptops"

- **brand** (VARCHAR(50))
  - Product manufacturer/brand name
  - Example: "Dell", "Samsung", "Nike"
  - Business use: Brand performance analysis

- **supplier** (VARCHAR(100))
  - Supplier name
  - Example: "Tech Distributors Inc"
  - Business use: Supplier relationship analysis

- **unit_cost** (DECIMAL(10,2))
  - Cost to FlexiMart per unit
  - Example: 40000.00
  - Business use: Margin analysis (selling price - cost)

- **standard_price** (DECIMAL(10,2), NOT NULL)
  - Current list price
  - Example: 52999.00
  - Business use: Discount calculations, price positioning

**Slowly Changing Dimension Attributes:**

- **effective_date** (DATE, NOT NULL)
  - Date when this version became active
  - Example: 2024-01-01
  - Enables point-in-time analysis

- **end_date** (DATE)
  - Date when this version was superseded
  - NULL for current version
  - Example: 2024-12-31 (if product was discontinued)

- **is_current** (BOOLEAN, NOT NULL, DEFAULT TRUE)
  - Flag indicating current version
  - Values: TRUE (current), FALSE (historical)
  - Simplifies queries for current products

**Table Characteristics:**
- **Size:** 1,000-50,000 rows (including historical versions)
- **Update frequency:** Weekly (new products, price changes)
- **Query pattern:** Product hierarchy navigation (category → subcategory)
- **SCD Type:** Type 2 (preserves history with new rows)

---

### DIMENSION TABLE: dim_customer

**Purpose:** Customer dimension providing demographic and geographic customer attributes

**Type:** Slowly Changing Dimension Type 2 (tracks customer changes)

**Cardinality:** One row per customer per version (10,000-1,000,000 rows)

**Attributes:**

- **customer_key** (INT, PRIMARY KEY, AUTO_INCREMENT)
  - Surrogate key for customer dimension
  - Unique identifier independent of source system
  - Enables tracking customer attribute changes
  - Example: 12

- **customer_id** (VARCHAR(20), NOT NULL)
  - Business/natural key from source system
  - Original customer identifier (e.g., "C001", "CUST12345")
  - May map to multiple customer_key values if customer changes
  - Example: "C001"

- **customer_name** (VARCHAR(100), NOT NULL)
  - Full customer name
  - Format: "First Last" or "Company Name"
  - Example: "Rahul Sharma"
  - Business use: Customer-level reporting

- **email** (VARCHAR(100))
  - Customer email address
  - Example: "rahul.sharma@gmail.com"
  - Business use: Marketing segmentation, customer contact

- **phone** (VARCHAR(20))
  - Customer phone number
  - Format: +91-XXXXXXXXXX
  - Example: "+91-9876543210"
  - Business use: Customer service, verification

- **city** (VARCHAR(50), NOT NULL)
  - Customer city
  - Example: "Mumbai"
  - Enables geographic analysis at city level

- **state** (VARCHAR(50), NOT NULL)
  - Customer state/province
  - Example: "Maharashtra"
  - Enables state-level roll-up analysis

- **postal_code** (VARCHAR(10))
  - ZIP/postal code
  - Example: "400001"
  - Business use: Geographic micro-segmentation

- **country** (VARCHAR(50), NOT NULL, DEFAULT 'India')
  - Customer country
  - Example: "India"
  - Enables international expansion analysis

**Customer Segmentation Attributes:**

- **customer_segment** (VARCHAR(20))
  - Customer tier classification
  - Values: VIP, Premium, Standard, New
  - Based on lifetime value and purchase frequency
  - Example: "Premium"
  - Business use: Targeted marketing, loyalty programs

- **registration_date** (DATE)
  - Date customer first registered
  - Example: 2023-06-15
  - Business use: Customer tenure analysis, cohort studies

- **customer_status** (VARCHAR(20), DEFAULT 'Active')
  - Account status
  - Values: Active, Inactive, Suspended, Closed
  - Example: "Active"
  - Business use: Active customer base reporting

**Slowly Changing Dimension Attributes:**

- **effective_date** (DATE, NOT NULL)
  - Date when this version became active
  - Example: 2024-01-01

- **end_date** (DATE)
  - Date when this version was superseded
  - NULL for current version

- **is_current** (BOOLEAN, NOT NULL, DEFAULT TRUE)
  - Flag indicating current version
  - Simplifies queries for current customers

**Table Characteristics:**
- **Size:** 50,000-2,000,000 rows (including historical versions)
- **Update frequency:** Daily (new customers, address changes, segment changes)
- **Query pattern:** Geographic hierarchy (country → state → city)
- **SCD Type:** Type 2 (preserves customer history)

---

## Section 2: Design Decisions (3 marks - 150 words)

### Granularity Choice: Transaction Line-Item Level

The fact table is designed at the **transaction line-item level** (one row per product per order), which represents the most atomic level of business transactions. This granularity was chosen for three strategic reasons:

**First, maximum analytical flexibility:** Line-item grain enables any level of aggregation upward—we can sum to order level, daily level, monthly level, or any desired grouping. A coarser grain (e.g., order level) would permanently lose product-level details, preventing questions like "Which products are frequently bought together?" or "What's the average quantity per product category?"

**Second, accurate measure calculations:** Many business metrics require line-item precision. For instance, calculating weighted average selling price needs individual quantities and prices. Discount effectiveness analysis requires knowing discounts per product, not just per order. Pre-aggregating to order level would make these calculations impossible or inaccurate.

**Third, future-proofing:** As FlexiMart's analytics needs evolve, line-item grain accommodates new requirements without schema changes. Product-level promotions, bundle analysis, and inventory forecasting all depend on this detailed granularity. The storage cost of additional rows is minimal compared to the analytical value gained.

### Surrogate Keys vs Natural Keys

The design uses **surrogate keys** (system-generated integers) instead of natural keys (business identifiers like product_id) for five compelling reasons:

**Performance:** Integer joins execute 3-5x faster than string comparisons. When fact_sales grows to millions of rows with billions of JOINs, this performance difference is critical for query response times.

**Slowly Changing Dimensions:** Surrogate keys enable tracking historical changes. When a product's category changes from "Electronics" to "Gadgets," we create a new dim_product row with a new product_key. Existing fact records remain unchanged, preserving accurate historical reporting. Natural keys would require updating millions of fact records.

**Independence from source systems:** If source system identifiers change (e.g., product ID format changes from "P001" to "PROD-001"), the warehouse is unaffected—only the dimension table updates. This decoupling prevents upstream changes from breaking the warehouse.

**Simplified loading:** ETL processes generate surrogate keys independently, avoiding conflicts from multiple source systems or merged companies with overlapping natural key ranges.

**Dimension versioning:** Multiple surrogate keys can map to one natural key, enabling point-in-time analysis. Query "sales in Q1 2024 using prices effective then" works seamlessly because each price version has a unique surrogate key.

### Support for Drill-Down and Roll-Up Operations

This star schema inherently supports **OLAP operations** through dimensional hierarchies:

**Drill-down (detail exploration):** Users start with aggregated views and progressively add detail. Example path: Total Sales → Sales by Year → Sales by Quarter → Sales by Month → Sales by Date → Individual Transactions. Each dimension provides natural hierarchies: Geography (Country → State → City), Product (Category → Subcategory → Product), Time (Year → Quarter → Month → Date).

**Roll-up (aggregation):** The reverse operation—removing dimension attributes to see higher-level summaries. From daily product sales, roll up to monthly category sales by removing date granularity and product details. The additive measures (quantity_sold, total_amount) aggregate correctly at any level.

**Slice and dice:** Fix one dimension while varying others. "Show January 2024 sales" (time slice) "across all product categories" (product dice) "by customer city" (geography dice). The star schema's denormalized structure makes these operations single-table queries with minimal JOINs, delivering sub-second response times even on large datasets.

---

## Section 3: Sample Data Flow (3 marks)

### Example Transaction Flow: Source System to Data Warehouse

This section illustrates how a complete business transaction flows from the operational database (OLTP) to the analytical warehouse (OLAP), demonstrating the ETL transformation process.

---

### **Source Transaction (OLTP - MySQL Database)**

```
ORDER HEADER:
-------------
Order ID: 101
Customer: John Doe (C025)
Email: john.doe@gmail.com
Order Date: 2024-01-15
Order Status: Completed
City: Mumbai
State: Maharashtra

ORDER LINE ITEM:
---------------
Order ID: 101
Product: Dell XPS 15 Laptop (P007)
Product Category: Electronics
Quantity: 2
Unit Price: ₹50,000.00
Discount: ₹5,000.00 (10% bulk discount)
Line Total: ₹95,000.00

SOURCE DATABASE TABLES:
----------------------
customers: (customer_id: C025, name: 'John Doe', city: 'Mumbai', ...)
products: (product_id: P007, name: 'Dell XPS 15', category: 'Electronics', ...)
orders: (order_id: 101, customer_id: C025, date: '2024-01-15', ...)
order_items: (order_id: 101, product_id: P007, qty: 2, price: 50000, ...)
```

---

### **ETL Transformation Process**

**Step 1: Extract**
- Read order_items table for completed orders
- JOIN with orders, customers, products tables
- Filter for new transactions since last ETL run

**Step 2: Transform**
- **Date Dimension Lookup:**
  - Input: order_date = '2024-01-15'
  - Lookup: Find matching dim_date.full_date
  - Output: date_key = 20240115

- **Product Dimension Lookup:**
  - Input: product_id = 'P007'
  - Lookup: Find current version (is_current = TRUE) in dim_product
  - If not exists, insert new product row
  - Output: product_key = 5

- **Customer Dimension Lookup:**
  - Input: customer_id = 'C025', city = 'Mumbai'
  - Lookup: Find current version in dim_customer
  - If changed (e.g., moved cities), insert new version
  - Output: customer_key = 12

- **Measure Calculations:**
  - quantity_sold = 2 (from source)
  - unit_price = 50000.00 (from source)
  - discount_amount = 5000.00 (from source)
  - total_amount = (2 × 50000) - 5000 = 95000.00

**Step 3: Load**
- Insert transformed record into fact_sales table
- Update ETL metadata (last_load_date, row_count)

---

### **Data Warehouse Tables (OLAP - Star Schema)**

#### **fact_sales Record:**
```
sale_key: 87654 (auto-generated surrogate key)
date_key: 20240115 (January 15, 2024)
product_key: 5 (Dell XPS 15 Laptop)
customer_key: 12 (John Doe from Mumbai)
quantity_sold: 2
unit_price: 50000.00
discount_amount: 5000.00
total_amount: 95000.00
```

#### **dim_date Record (pre-loaded):**
```
date_key: 20240115
full_date: 2024-01-15
day_of_week: Monday
day_of_month: 15
month: 1
month_name: January
quarter: Q1
year: 2024
is_weekend: FALSE
is_holiday: FALSE
```

#### **dim_product Record:**
```
product_key: 5
product_id: P007
product_name: Dell XPS 15 Laptop
category: Electronics
subcategory: Laptops
brand: Dell
supplier: Tech Distributors Inc
unit_cost: 40000.00
standard_price: 52999.00
effective_date: 2024-01-01
end_date: NULL
is_current: TRUE
```

#### **dim_customer Record:**
```
customer_key: 12
customer_id: C025
customer_name: John Doe
email: john.doe@gmail.com
phone: +91-9876543210
city: Mumbai
state: Maharashtra
postal_code: 400001
country: India
customer_segment: Premium
registration_date: 2023-08-15
customer_status: Active
effective_date: 2024-01-01
end_date: NULL
is_current: TRUE
```

---

### **Analytical Query Example**

Now business users can easily query this denormalized structure:

```sql
-- "What were total sales in Mumbai for Electronics in January 2024?"
SELECT 
    d.month_name,
    c.city,
    p.category,
    SUM(f.total_amount) as total_revenue,
    SUM(f.quantity_sold) as total_units,
    COUNT(DISTINCT f.customer_key) as unique_customers
FROM 
    fact_sales f
    JOIN dim_date d ON f.date_key = d.date_key
    JOIN dim_customer c ON f.customer_key = c.customer_key
    JOIN dim_product p ON f.product_key = p.product_key
WHERE 
    d.year = 2024
    AND d.month = 1
    AND c.city = 'Mumbai'
    AND p.category = 'Electronics'
GROUP BY 
    d.month_name, c.city, p.category;
```

**Query Result:**
```
month_name | city   | category    | total_revenue | total_units | unique_customers
-----------|--------|-------------|---------------|-------------|------------------
January    | Mumbai | Electronics | 95,000.00     | 2           | 1
```

**Query Performance:**
- **Execution time:** <50ms (indexed foreign keys)
- **JOINs:** 3 simple JOINs on integer keys
- **Aggregation:** Fast SUM/COUNT operations
- **Scalability:** Performance remains consistent even with millions of fact records

---

### **Key Transformation Points**

1. **Denormalization:** Customer and product attributes duplicated in dimensions (not normalized like OLTP)

2. **Surrogate Key Mapping:**
   - Source: C025 (string) → Warehouse: 12 (integer)
   - Source: P007 (string) → Warehouse: 5 (integer)
   - Source: '2024-01-15' (date) → Warehouse: 20240115 (integer)

3. **Historical Preservation:**
   - unit_price stored in fact (not referenced from dim_product)
   - Ensures historical accuracy even if product price changes tomorrow

4. **Pre-calculated Metrics:**
   - total_amount calculated during ETL
   - Avoids runtime calculation: (qty × price - discount)
   - Trade-off: Storage space for query performance

5. **Dimension Versioning:**
   - If John Doe moves from Mumbai to Delhi, new dim_customer row created
   - Historical facts (customer_key=12) still link to "Mumbai" version
   - Current facts link to new customer_key for "Delhi" version
   - Enables point-in-time reporting: "Where did customers live when they made purchases?"

---

## Implementation Notes

### ETL Process Overview

**Frequency:** Daily batch load at 2:00 AM

**Steps:**
1. **Extract:** Pull yesterday's completed transactions from OLTP
2. **Transform:** Dimension lookups, surrogate key assignment, calculations
3. **Load:** Insert into fact_sales, update dimension SCDs if needed
4. **Validate:** Row counts, referential integrity checks, data quality rules

**Data Freshness:** Next-day reporting (T+1)

---

### Query Performance Considerations

**Indexes:**
```sql
CREATE INDEX idx_fact_date ON fact_sales(date_key);
CREATE INDEX idx_fact_product ON fact_sales(product_key);
CREATE INDEX idx_fact_customer ON fact_sales(customer_key);
CREATE INDEX idx_date_year_month ON dim_date(year, month);
CREATE INDEX idx_product_category ON dim_product(category);
CREATE INDEX idx_customer_city ON dim_customer(city, state);
```

**Partitioning:** fact_sales partitioned by date_key (monthly partitions)

**Aggregation Tables:** Pre-aggregated monthly summaries for faster dashboards

---

### Business Intelligence Use Cases

1. **Sales Trending:** Compare this month vs last month vs same month last year
2. **Product Performance:** Top 10 products by revenue, identify declining products
3. **Customer Segmentation:** RFM analysis (Recency, Frequency, Monetary)
4. **Geographic Analysis:** Sales heatmaps by city/state
5. **Seasonal Patterns:** Holiday sales impact, weekday vs weekend trends
6. **Margin Analysis:** Product profitability (selling price vs unit cost)

---

## Conclusion

This star schema design provides FlexiMart with a robust, scalable foundation for analytical reporting. The line-item grain ensures maximum flexibility, surrogate keys enable historical tracking, and the denormalized structure delivers fast query performance. The schema supports intuitive drill-down/roll-up operations while maintaining accurate historical context through slowly changing dimensions.

**Schema Benefits:**
✅ Fast query performance (<1 second for most reports)  
✅ Intuitive structure for business users  
✅ Scalable to billions of transactions  
✅ Historical accuracy preserved  
✅ Flexible for ad-hoc analysis  

---

**Document Version:** 1.0  
**Last Updated:** January 2026  
**Status:** Ready for Implementation

---

**End of Star Schema Design Documentation**
