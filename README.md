README
E-Commerce Database Management System
Database Management Systems Final Project
Student Name: Ayşe Neva Ağca
Student ID: 23040102041
Department: Computer Engineering (English)

1. Project Overview
This project implements a complete E-Commerce Database Management System using PostgreSQL. The system was designed and developed throughout three project phases and demonstrates both fundamental and advanced database concepts.
The database simulates the operations of an online shopping platform and supports:
	•	Customer account management
	•	Product and category management
	•	Brand and supplier management
	•	Shopping cart operations
	•	Order processing
	•	Payment processing
	•	Shipment tracking
	•	Warehouse management
	•	Inventory monitoring
	•	Product reviews
	•	Wishlist management
	•	Return request handling
	•	Audit logging and business rule enforcement
The project also includes advanced PostgreSQL features such as complex SQL queries, PL/pgSQL user-defined functions, stored procedures, and database triggers.

2. Project Structure
The submission package contains the following files:
2.1 SQL Script
Ayse_Neva_Agca_23040102041_Phase2_Phase3.sql
This is the main PostgreSQL script of the project.
The script contains:
Section 0 – Cleanup
Drops all previously created database objects using DROP TABLE IF EXISTS statements to allow safe re-execution of the script.
Section 1 – Table Definitions
Creates all database tables including:
	•	Person, Customer, Employee, Admin, Support_Agent, Supplier_Contact
	•	Account, Address, Supplier, Brand, Brand_Supplied_By
	•	Category, Electronics, Clothing, Product, Product_Image
	•	Shopping_Cart, Cart_Item, Orders, Order_Item
	•	Payment, Credit_Card, Bank_Transfer, Digital_Wallet
	•	Carrier, Warehouse, Shipment, Inventory_Log
	•	Review, Wishlist, Return_Request, Audit_Log
Primary keys, foreign keys, check constraints, unique constraints, and referential actions are implemented.
Section 2 – Sample Data
Populates the database with realistic sample records for testing purposes.
Section 3 – User Defined Functions
	•	Function 1: fn_CalculateNetPrice() - Calculates the final product price after discount application.
	•	Function 2: fn_GetCustomerOrders() - Returns the complete order history of a customer.
Section 4 – Stored Procedures
	•	Procedure 1: sp_BulkRestockWarehouse() - Performs batch inventory operations using arrays and FOREACH loops.
	•	Procedure 2: sp_ApplyLoyaltyPoints() - Manages customer loyalty point balances while preventing negative values.
Section 5 – Triggers
Five database triggers were implemented:
	1	Product Price Audit (trg_AfterProductPriceUpdate)
	2	Order Status Audit (trg_AfterOrderStatusUpdate)
	3	Cart Quantity Validation (trg_BeforeCartItemInsert)
	4	Return Request Logging (trg_AfterReturnRequestInsert)
	5	Product Review Verification (trg_BeforeReviewInsert)
Section 6 – Complex SQL Queries
Five advanced SQL queries demonstrate joins, aggregation functions, GROUP BY operations, HAVING clauses, subqueries, sorting, and filtering.
Sections 7–9 – Testing
The script contains comprehensive test cases for user-defined functions, stored procedures, and triggers to verify correct execution.

2.2 Project Report
DATABASE_REPORT.pdf
The report documents the entire development process and includes requirements analysis, ER designs, normalization steps, query explanations, and test screenshots.

2.3 ER/EER Diagram
ER_Diagram.pdf
Contains the final Entity-Relationship diagram illustrating entities, attributes, primary keys, foreign keys, and cardinalities.

3. Software Requirements
The project was developed and verified using:
	•	PostgreSQL 15+
	•	DBeaver (Database Manager)

4. Execution Instructions
Follow the steps below to run the project:
Step 1: Create a new PostgreSQL database instance (e.g., CREATE DATABASE eticaret;).
Step 2: Open DBeaver and connect to your local PostgreSQL server.
Step 3: Open the SQL script file: Ayse_Neva_Agca_23040102041_Phase2_Phase3.sql
Step 4: Execute the script from beginning to end using the "Execute Entire Script" option (Alt + X) in DBeaver.
Step 5: Review the generated outputs, query tables, and automated test logs in the DBeaver Results panel.

5. Features Demonstrated
	•	Relational Database Design & ER Modeling
	•	Normalization (1NF, 2NF, 3NF)
	•	Referential Integrity & Constraints (ON DELETE CASCADE/SET NULL)
	•	Advanced PL/pgSQL Programming (Functions & Stored Procedures)
	•	Automated Trigger Routines & Exception Handling (DO blocks)
	•	Complex Relational Queries & Audit Logging