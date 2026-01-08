# FlexiMart Database Schema Documentation

**Database Name:** fleximart  
**Version:** 1.0  
**Date:** January 2026  
**Author:** Student Name  

---

## Table of Contents
1. [Entity-Relationship Description](#entity-relationship-description)
2. [Normalization Explanation](#normalization-explanation)
3. [Sample Data Representation](#sample-data-representation)

---

## Entity-Relationship Description

### ENTITY: customers

**Purpose:** Stores master data for all registered customers of FlexiMart e-commerce platform.

**Attributes:**
- `customer_id` (INT, PRIMARY KEY, AUTO_INCREMENT): Unique identifier automatically generated for each customer. Serves as the primary key and is referenced by the orders table.
- `first_name` (VARCHAR(50), NOT NULL): Customer's first name or given name. Required field for customer identification.
- `last_name` (VARCHAR(50), NOT NULL): Customer's last name or family name. Required field for customer identification.
- `email` (VARCHAR(100), UNIQUE, NOT NULL): Customer's email address. Must be unique across all customers and serves as the primary contact method. Used for order confirmations and marketing communications.
- `phone` (VARCHAR(20), NULLABLE): Customer's contact phone number in standardized format (+91-XXXXXXXXXX). Optional field as email is the primary contact method.
- `city` (VARCHAR(50), NULLABLE): City where the customer resides. Used for shipping, analytics, and regional marketing.
- `registration_date` (DATE, NULLABLE): Date when the customer registered on the platform. Used for customer lifecycle analysis and cohort studies.

**Relationships:**
- One customer can place **MANY** orders (1:M relationship with `orders` table)
- A customer must exist before an order can be placed (enforced by foreign key constraint)
- Customer deletion is restricted if orders exist (RESTRICT constraint protects referential integrity)

**Business Rules:**
- Email must be unique (no duplicate accounts)
- Customer cannot be deleted if they have existing orders
- First name and last name are mandatory
- Phone number is optional but recommended

---

### ENTITY: products

**Purpose:** Stores the complete product catalog including inventory information for all items available for sale on FlexiMart.

**Attributes:**
- `product_id` (INT, PRIMARY KEY, AUTO_INCREMENT): Unique identifier automatically generated for each product. Serves as the primary key and is referenced by the order_items table.
- `product_name` (VARCHAR(100), NOT NULL): Full descriptive name of the product. Required field for product identification and display.
- `category` (VARCHAR(50), NOT NULL): Product category classification (e.g., Electronics, Fashion, Groceries). Used for browsing, filtering, and analytics. Standardized to Title Case format.
- `price` (DECIMAL(10,2), NOT NULL): Current selling price of the product in rupees. Supports up to 8 digits before decimal and 2 digits after (maximum: ₹99,999,999.99). Required field as all products must have a price.
- `stock_quantity` (INT, DEFAULT 0): Current available inventory count. Defaults to 0 if not specified. Updated when orders are placed or inventory is received.

**Relationships:**
- One product can appear in **MANY** order items (1:M relationship with `order_items` table)
- A product must exist before it can be added to an order (enforced by foreign key constraint)
- Product deletion is restricted if it appears in any orders (RESTRICT constraint protects historical data)

**Business Rules:**
- Product must have a valid price greater than 0
- Stock quantity cannot be negative
- Category names are standardized (Title Case)
- Product cannot be deleted if it has been ordered

---

### ENTITY: orders

**Purpose:** Stores order header information representing a complete customer purchase transaction. Each order can contain multiple products (stored in order_items table).

**Attributes:**
- `order_id` (INT, PRIMARY KEY, AUTO_INCREMENT): Unique identifier automatically generated for each order. Serves as the primary key and is referenced by the order_items table.
- `customer_id` (INT, FOREIGN KEY, NOT NULL): References the customer who placed the order. Links to `customers.customer_id`. Required field as every order must have a customer.
- `order_date` (DATE, NOT NULL): Date when the order was placed. Used for order tracking, reporting, and analytics. Required field for all orders.
- `total_amount` (DECIMAL(10,2), NOT NULL): Total monetary value of the entire order including all items. Supports up to 8 digits before decimal and 2 digits after. Should equal the sum of all subtotals in order_items.
- `status` (VARCHAR(20), DEFAULT 'Pending'): Current status of the order. Common values: 'Pending', 'Completed', 'Cancelled', 'Shipped', 'Delivered'. Defaults to 'Pending' for new orders.

**Relationships:**
- **MANY** orders belong to one customer (M:1 relationship with `customers` table)
- One order contains **MANY** order items (1:M relationship with `order_items` table)
- Order is associated with exactly one customer (enforced by NOT NULL foreign key)
- Deleting an order cascades to delete all associated order items

**Business Rules:**
- Every order must have a customer (customer_id NOT NULL)
- Order date is required
- Total amount must be positive
- Order status defaults to 'Pending'
- Deleting an order automatically deletes all its items (CASCADE)
- Customer cannot be deleted if they have orders (RESTRICT on customer side)

---

### ENTITY: order_items

**Purpose:** Stores individual line items for each order, representing the specific products purchased, their quantities, and prices at the time of purchase. This is the intersection table between orders and products.

**Attributes:**
- `order_item_id` (INT, PRIMARY KEY, AUTO_INCREMENT): Unique identifier automatically generated for each order line item. Serves as the primary key.
- `order_id` (INT, FOREIGN KEY, NOT NULL): References the order to which this item belongs. Links to `orders.order_id`. Required field as every item must belong to an order.
- `product_id` (INT, FOREIGN KEY, NOT NULL): References the product that was ordered. Links to `products.product_id`. Required field as every item must be a valid product.
- `quantity` (INT, NOT NULL): Number of units of this product ordered. Must be a positive integer. Required field.
- `unit_price` (DECIMAL(10,2), NOT NULL): Price per unit of the product **at the time of purchase**. Stored separately from the products table to preserve historical pricing. Required field.
- `subtotal` (DECIMAL(10,2), NOT NULL): Total price for this line item, calculated as quantity × unit_price. Required field. Sum of all subtotals should equal order.total_amount.

**Relationships:**
- **MANY** order items belong to one order (M:1 relationship with `orders` table)
- **MANY** order items reference one product (M:1 relationship with `products` table)
- Each order item is associated with exactly one order and one product
- Deleting an order cascades to delete all its items (CASCADE constraint)
- Product cannot be deleted if it appears in any order items (RESTRICT constraint)

**Business Rules:**
- Every order item must have both order_id and product_id (NOT NULL)
- Quantity must be positive (business logic validation)
- Unit price is captured at time of purchase (historical pricing)
- Subtotal = quantity × unit_price (business logic calculation)
- If order is deleted, all associated items are deleted (CASCADE)
- Product cannot be deleted if it's in any order (RESTRICT)

---

## Normalization Explanation

### Third Normal Form (3NF) Justification

The FlexiMart database schema is designed to satisfy Third Normal Form (3NF), which requires that:
1. The database is in Second Normal Form (2NF)
2. There are no transitive dependencies (non-key attributes depend only on the primary key)

**First Normal Form (1NF) Compliance:**
All tables satisfy 1NF as each column contains atomic values (no repeating groups or arrays). For example, customer names are split into `first_name` and `last_name` rather than storing a full name. Each cell contains a single value, and each record is unique with a primary key.

**Second Normal Form (2NF) Compliance:**
The schema satisfies 2NF because all non-key attributes are fully functionally dependent on the entire primary key. In tables with composite natural keys (like order_items conceptually linking orders and products), we use a surrogate key (`order_item_id`) to ensure all attributes depend on the single primary key rather than partial dependencies.

**Third Normal Form (3NF) Compliance:**
The schema satisfies 3NF by eliminating transitive dependencies. Each non-key attribute depends directly on the primary key, not on other non-key attributes. For example:
- Customer city depends on `customer_id`, not on email or phone
- Product price depends on `product_id`, not on category
- Order total depends on `order_id`, not on customer information
- Unit price in order_items depends on `order_item_id`, not on product_id (historical pricing)

### Functional Dependencies

**customers table:**
```
customer_id → first_name, last_name, email, phone, city, registration_date
email → customer_id (via UNIQUE constraint)
```

**products table:**
```
product_id → product_name, category, price, stock_quantity
```

**orders table:**
```
order_id → customer_id, order_date, total_amount, status
```

**order_items table:**
```
order_item_id → order_id, product_id, quantity, unit_price, subtotal
```

### Avoiding Anomalies

**Update Anomalies Avoided:**
- **Customer Information:** If a customer changes their phone number or city, we only update one record in the `customers` table. Without normalization, if customer data were stored in every order record, we would need to update multiple rows, risking inconsistency.
- **Product Pricing:** Current product prices are stored in the `products` table. Historical prices are stored in `order_items.unit_price` at the time of purchase. This prevents issues when product prices change—past orders retain their original pricing.
- **Category Standardization:** Product categories are stored once per product. If we decided to rename "Electronics" to "Electronic Devices," we update only the products table, not every order record.

**Insert Anomalies Avoided:**
- **New Products:** We can add products to the catalog even if they haven't been ordered yet. Without normalization (if products were only defined in orders), we couldn't maintain a product catalog independently.
- **New Customers:** Customers can register (be inserted) without placing orders. If customer data only existed in orders, we couldn't have registered customers without purchases.
- **Flexible Order Creation:** We can create orders referencing existing customers and products without duplicating their information.

**Delete Anomalies Avoided:**
- **Order Deletion:** When an order is deleted, we don't lose customer or product information since they're stored in separate tables. The CASCADE constraint ensures order_items are properly cleaned up.
- **Customer Retention:** If all of a customer's orders are deleted, the customer record remains (useful for marketing and reactivation campaigns).
- **Product History:** If a product is discontinued (deleted from products), we use RESTRICT constraint to prevent deletion if it appears in historical orders, preserving transaction history.

### Design Benefits

This normalized structure provides:
1. **Data Integrity:** Foreign key constraints ensure referential integrity
2. **Storage Efficiency:** No redundant data storage
3. **Maintainability:** Changes propagate correctly through relationships
4. **Scalability:** Easy to add new products, customers, and orders
5. **Historical Accuracy:** Order_items preserves pricing at time of purchase
6. **Query Flexibility:** Well-defined relationships enable complex analytical queries

---

## Sample Data Representation

### Sample Records: customers

| customer_id | first_name | last_name | email | phone | city | registration_date |
|-------------|------------|-----------|-------|-------|------|-------------------|
| 1 | Rahul | Sharma | rahul.sharma@gmail.com | +91-9876543210 | Bangalore | 2023-01-15 |
| 2 | Priya | Patel | priya.patel@yahoo.com | +91-9988776655 | Mumbai | 2023-02-20 |
| 3 | Sneha | Reddy | sneha.reddy@gmail.com | +91-9123456789 | Hyderabad | 2023-04-15 |

**Notes:**
- `customer_id` is auto-incremented by the database
- `email` must be unique across all customers
- `phone` follows standardized format: +91-XXXXXXXXXX
- `registration_date` in YYYY-MM-DD format

---

### Sample Records: products

| product_id | product_name | category | price | stock_quantity |
|------------|--------------|----------|-------|----------------|
| 1 | Samsung Galaxy S21 | Electronics | 45999.00 | 150 |
| 2 | Nike Running Shoes | Fashion | 3499.00 | 80 |
| 3 | Levi's Jeans | Fashion | 2999.00 | 120 |
| 4 | Sony Headphones | Electronics | 1999.00 | 200 |
| 5 | Organic Almonds | Groceries | 899.00 | 250 |

**Notes:**
- `product_id` is auto-incremented by the database
- `category` is standardized to Title Case (Electronics, Fashion, Groceries)
- `price` stored as DECIMAL(10,2) for monetary precision
- `stock_quantity` defaults to 0 if not provided

---

### Sample Records: orders

| order_id | customer_id | order_date | total_amount | status |
|----------|-------------|------------|--------------|--------|
| 1 | 1 | 2024-01-15 | 45999.00 | Completed |
| 2 | 2 | 2024-01-16 | 5998.00 | Completed |
| 3 | 3 | 2024-01-18 | 1999.00 | Pending |

**Notes:**
- `order_id` is auto-incremented by the database
- `customer_id` is a foreign key referencing customers.customer_id
- `order_date` in YYYY-MM-DD format
- `total_amount` equals sum of all order_items.subtotal for this order
- `status` defaults to 'Pending', common values: Completed, Cancelled, Shipped

---

### Sample Records: order_items

| order_item_id | order_id | product_id | quantity | unit_price | subtotal |
|---------------|----------|------------|----------|------------|----------|
| 1 | 1 | 1 | 1 | 45999.00 | 45999.00 |
| 2 | 2 | 3 | 2 | 2999.00 | 5998.00 |
| 3 | 3 | 4 | 1 | 1999.00 | 1999.00 |

**Notes:**
- `order_item_id` is auto-incremented by the database
- `order_id` is a foreign key referencing orders.order_id
- `product_id` is a foreign key referencing products.product_id
- `unit_price` captures the price **at time of purchase** (may differ from current product price)
- `subtotal` = quantity × unit_price
- Sum of all subtotals for an order should equal orders.total_amount

---

### Sample Data Flow Example

**Complete Transaction Flow:**

**Step 1:** Customer "Rahul Sharma" (customer_id=1) places an order

**Step 2:** Order created:
```
orders table:
order_id=1, customer_id=1, order_date=2024-01-15, total_amount=48998.00, status=Pending
```

**Step 3:** Order items added (2 products):
```
order_items table:
- order_item_id=1, order_id=1, product_id=1, quantity=1, unit_price=45999.00, subtotal=45999.00
- order_item_id=2, order_id=1, product_id=4, quantity=1, unit_price=2999.00, subtotal=2999.00
```

**Step 4:** Verification:
- Customer exists: ✓ (customer_id=1)
- Products exist: ✓ (product_id=1 and 4)
- Total calculation: 45999.00 + 2999.00 = 48998.00 ✓
- Foreign keys valid: ✓
- Order status updated to: Completed

---

## Summary

This database schema provides a robust, normalized structure for FlexiMart's e-commerce operations. The design:
- ✅ Maintains data integrity through foreign key constraints
- ✅ Eliminates redundancy through proper normalization (3NF)
- ✅ Preserves historical data (pricing at time of purchase)
- ✅ Supports scalable business operations
- ✅ Enables complex analytical queries
- ✅ Prevents data anomalies through proper table design

**Version History:**
- v1.0 (January 2026): Initial schema design and documentation

---

**End of Documentation**