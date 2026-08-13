# E-Commerce Database Management System

A PostgreSQL-based E-Commerce Database Management System developed as a Database Management Systems final project.

## 📌 Project Overview

This project simulates the core operations of an online shopping platform and was developed progressively through three project phases.

The system supports:

* Customer account management
* Product and category management
* Brand and supplier management
* Shopping cart operations
* Order processing
* Payment processing
* Shipment tracking
* Warehouse and inventory management
* Product reviews
* Wishlist management
* Return request handling
* Audit logging and business rule enforcement

The project demonstrates both fundamental and advanced relational database concepts, including database normalization, complex SQL queries, PL/pgSQL functions, stored procedures, triggers, constraints, and referential integrity.

## 🛠️ Technologies

* **PostgreSQL 15+**
* **PL/pgSQL**
* **DBeaver**
* SQL

## 🗂️ Database Design

The final database consists of more than 30 interconnected tables representing different components of an e-commerce platform.

The database includes:

* Primary keys and foreign keys
* Unique and check constraints
* Referential integrity
* `ON DELETE CASCADE`
* `ON DELETE RESTRICT`
* `ON DELETE SET NULL`
* Normalization up to 3NF

The project also includes an Entity-Relationship (ER) design and a detailed project report documenting the database development process.

## ⚙️ Advanced Database Features

### Complex SQL Queries

Five complex queries were implemented using:

* `INNER JOIN`
* `LEFT OUTER JOIN`
* Aggregation functions
* `GROUP BY`
* `HAVING`
* Subqueries
* Derived tables
* Filtering and sorting

### User-Defined Functions

Two PL/pgSQL functions were implemented:

* `fn_CalculateNetPrice()` — Calculates the final product price after applying a discount.
* `fn_GetCustomerOrders()` — Retrieves the complete order history of a customer.

### Stored Procedures

Two stored procedures were implemented:

* `sp_BulkRestockWarehouse()` — Performs batch inventory operations using arrays and `FOREACH` loops.
* `sp_ApplyLoyaltyPoints()` — Manages customer loyalty points while preventing negative balances.

### Database Triggers

Five triggers were implemented for automated business rules and auditing:

1. Product Price Audit
2. Order Status Audit
3. Cart Quantity Validation
4. Return Request Logging
5. Product Review Verification

These triggers provide automated validation, audit logging, and business-rule enforcement.

## 📁 Project Files

| File                     | Description                     |
| ------------------------ | ------------------------------- |
| `ecommerce_database.sql` | Main PostgreSQL database script |
| `DATABASE_REPORT 3.pdf`  | Detailed project report         |
| `README.md`              | Project documentation           |

## ▶️ How to Run

### Requirements

* PostgreSQL 15 or later
* DBeaver or another PostgreSQL-compatible database client

### Steps

1. Create a new PostgreSQL database.
2. Connect to the database using DBeaver.
3. Open `ecommerce_database.sql`.
4. Execute the entire SQL script.
5. Review the generated tables, query results, and test outputs.

The script includes cleanup statements that allow the database objects to be recreated when necessary.

## 📚 Documentation

The project report contains:

* Requirements analysis
* ER design
* Database schema
* Normalization process
* SQL query explanations
* PL/pgSQL functions
* Stored procedures
* Database triggers
* Testing results

## 🎯 Concepts Demonstrated

* Relational Database Design
* ER Modeling
* Database Normalization
* SQL
* PostgreSQL
* PL/pgSQL
* Complex Queries
* User-Defined Functions
* Stored Procedures
* Database Triggers
* Referential Integrity
* Constraint Management
* Audit Logging
* Business Rule Enforcement
