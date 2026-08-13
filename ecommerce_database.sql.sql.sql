-- ============================================================
-- PHASE 2 & PHASE 3 - POSTGRESQL (PL/pgSQL)
-- Student : Ayse Neva Agca
-- ID      : 23040102041
-- Dept.   : Computer Engineering (English)
-- DBMS    : PostgreSQL 15+
-- ============================================================


-- ============================================================
-- SECTION 0: CLEANUP — DROP ALL OBJECTS (safe re-run)
-- ============================================================
DROP TABLE IF EXISTS Audit_Log         CASCADE;
DROP TABLE IF EXISTS Return_Request    CASCADE;
DROP TABLE IF EXISTS Wishlist          CASCADE;
DROP TABLE IF EXISTS Review            CASCADE;
DROP TABLE IF EXISTS Inventory_Log     CASCADE;
DROP TABLE IF EXISTS Shipment          CASCADE;
DROP TABLE IF EXISTS Carrier           CASCADE;
DROP TABLE IF EXISTS Warehouse         CASCADE;
DROP TABLE IF EXISTS Digital_Wallet    CASCADE;
DROP TABLE IF EXISTS Bank_Transfer     CASCADE;
DROP TABLE IF EXISTS Credit_Card       CASCADE;
DROP TABLE IF EXISTS Payment           CASCADE;
DROP TABLE IF EXISTS Order_Item        CASCADE;
DROP TABLE IF EXISTS Orders            CASCADE;
DROP TABLE IF EXISTS Cart_Item         CASCADE;
DROP TABLE IF EXISTS Shopping_Cart     CASCADE;
DROP TABLE IF EXISTS Product_Image     CASCADE;
DROP TABLE IF EXISTS Clothing          CASCADE;
DROP TABLE IF EXISTS Electronics       CASCADE;
DROP TABLE IF EXISTS Product           CASCADE;
DROP TABLE IF EXISTS Category          CASCADE;
DROP TABLE IF EXISTS Brand_Supplied_By CASCADE;
DROP TABLE IF EXISTS Brand             CASCADE;
DROP TABLE IF EXISTS Supplier          CASCADE;
DROP TABLE IF EXISTS Address           CASCADE;
DROP TABLE IF EXISTS Account           CASCADE;
DROP TABLE IF EXISTS Supplier_Contact  CASCADE;
DROP TABLE IF EXISTS Support_Agent     CASCADE;
DROP TABLE IF EXISTS Admin             CASCADE;
DROP TABLE IF EXISTS Employee          CASCADE;
DROP TABLE IF EXISTS Customer          CASCADE;
DROP TABLE IF EXISTS Person            CASCADE;


-- ============================================================
-- SECTION 1: TABLE DEFINITIONS (Phase 2)
-- ============================================================

-- Base entity: every human being in the system
CREATE TABLE Person (
    Person_ID  SERIAL       PRIMARY KEY,
    First_Name VARCHAR(50)  NOT NULL,
    Last_Name  VARCHAR(50)  NOT NULL,
    Email      VARCHAR(100) NOT NULL UNIQUE,
    Phone      VARCHAR(20)
);

-- Subtype: customer with a loyalty-points balance
CREATE TABLE Customer (
    Person_ID      INT PRIMARY KEY REFERENCES Person(Person_ID) ON DELETE CASCADE,
    Loyalty_Points INT DEFAULT 0
);

-- Subtype: paid staff member
CREATE TABLE Employee (
    Person_ID INT PRIMARY KEY REFERENCES Person(Person_ID) ON DELETE CASCADE,
    Salary    DECIMAL(10,2),
    Hire_Date DATE,
    Job_Title VARCHAR(100),
    SSN       VARCHAR(20) UNIQUE
);

-- Subtype of Employee: administrator with an access level
CREATE TABLE Admin (
    Person_ID    INT PRIMARY KEY REFERENCES Employee(Person_ID) ON DELETE CASCADE,
    Access_Level VARCHAR(50)
);

-- Subtype of Employee: customer-support agent
CREATE TABLE Support_Agent (
    Person_ID  INT PRIMARY KEY REFERENCES Employee(Person_ID) ON DELETE CASCADE,
    Shift_Type VARCHAR(20)
);

-- Subtype of Person: external supplier contact
CREATE TABLE Supplier_Contact (
    Person_ID INT PRIMARY KEY REFERENCES Person(Person_ID) ON DELETE CASCADE
);

-- Online account attached to one customer
CREATE TABLE Account (
    Account_ID    SERIAL       PRIMARY KEY,
    Person_ID     INT          NOT NULL UNIQUE REFERENCES Customer(Person_ID) ON DELETE CASCADE,
    Username      VARCHAR(50)  NOT NULL UNIQUE,
    Password_Hash VARCHAR(255) NOT NULL,
    Last_Login    TEXT
);

-- Delivery / billing address for a customer
CREATE TABLE Address (
    Address_ID   SERIAL       PRIMARY KEY,
    Person_ID    INT          NOT NULL REFERENCES Customer(Person_ID) ON DELETE CASCADE,
    City         VARCHAR(100),
    Street       VARCHAR(255),
    Zip_Code     VARCHAR(20),
    Address_Type VARCHAR(20)  -- e.g. 'Billing', 'Shipping'
);

-- Company that manufactures/supplies goods
CREATE TABLE Supplier (
    Supplier_ID  SERIAL       PRIMARY KEY,
    Manufacturer VARCHAR(255) NOT NULL
);

-- Product brand (e.g. Samsung, Nike)
CREATE TABLE Brand (
    Brand_ID   SERIAL       PRIMARY KEY,
    Brand_Name VARCHAR(100) NOT NULL
);

-- Many-to-many: which supplier provides which brand
CREATE TABLE Brand_Supplied_By (
    Brand_ID    INT REFERENCES Brand(Brand_ID)       ON DELETE CASCADE,
    Supplier_ID INT REFERENCES Supplier(Supplier_ID) ON DELETE CASCADE,
    PRIMARY KEY (Brand_ID, Supplier_ID)
);

-- Top-level product grouping
CREATE TABLE Category (
    Category_ID   SERIAL       PRIMARY KEY,
    Category_Name VARCHAR(100) NOT NULL
);

-- Specialised category: electronics (has warranty info)
CREATE TABLE Electronics (
    Category_ID     INT PRIMARY KEY REFERENCES Category(Category_ID) ON DELETE CASCADE,
    Warranty_Period VARCHAR(50) NOT NULL
);

-- Specialised category: clothing (has size & material)
CREATE TABLE Clothing (
    Category_ID INT PRIMARY KEY REFERENCES Category(Category_ID) ON DELETE CASCADE,
    Size        VARCHAR(20)  NOT NULL,
    Material    VARCHAR(100) NOT NULL
);

-- Core product listing
CREATE TABLE Product (
    Product_ID   SERIAL        PRIMARY KEY,
    Product_Name VARCHAR(255)  NOT NULL,
    Base_Price   DECIMAL(10,2) NOT NULL,
    Description  TEXT,
    SKU          VARCHAR(50)   NOT NULL UNIQUE,
    Discount     DECIMAL(5,2)  DEFAULT 0.00,
    Category_ID  INT           REFERENCES Category(Category_ID) ON DELETE SET NULL,
    Brand_ID     INT           REFERENCES Brand(Brand_ID)       ON DELETE SET NULL
);

-- One or more images per product
CREATE TABLE Product_Image (
    Image_ID   SERIAL       PRIMARY KEY,
    Product_ID INT          NOT NULL REFERENCES Product(Product_ID) ON DELETE CASCADE,
    URL        VARCHAR(500) NOT NULL,
    Alt_Text   VARCHAR(255)
);

-- Each customer has exactly one shopping cart
CREATE TABLE Shopping_Cart (
    Cart_ID      SERIAL PRIMARY KEY,
    Customer_ID  INT    NOT NULL UNIQUE REFERENCES Customer(Person_ID) ON DELETE CASCADE,
    Created_Date DATE
);

-- Line items inside a shopping cart
CREATE TABLE Cart_Item (
    Cart_Item_ID SERIAL PRIMARY KEY,
    Cart_ID      INT    NOT NULL REFERENCES Shopping_Cart(Cart_ID) ON DELETE CASCADE,
    Product_ID   INT    NOT NULL REFERENCES Product(Product_ID)    ON DELETE CASCADE,
    Quantity     INT    NOT NULL DEFAULT 1
);

-- Placed orders
CREATE TABLE Orders (
    Order_ID     SERIAL        PRIMARY KEY,
    Person_ID    INT           NOT NULL REFERENCES Customer(Person_ID) ON DELETE RESTRICT,
    Order_Date   DATE          NOT NULL,
    Total_Amount DECIMAL(10,2) NOT NULL,
    Order_Status VARCHAR(50)   DEFAULT 'Pending'
);

-- Individual products within an order (snapshot price at time of purchase)
CREATE TABLE Order_Item (
    Order_Item_ID          SERIAL        PRIMARY KEY,
    Order_ID               INT           NOT NULL REFERENCES Orders(Order_ID)  ON DELETE CASCADE,
    Product_ID             INT           NOT NULL REFERENCES Product(Product_ID) ON DELETE RESTRICT,
    Quantity               INT           NOT NULL,
    Unit_Price_at_Purchase DECIMAL(10,2) NOT NULL
);

-- One payment record per order
CREATE TABLE Payment (
    Payment_ID   SERIAL        PRIMARY KEY,
    Order_ID     INT           NOT NULL UNIQUE REFERENCES Orders(Order_ID) ON DELETE CASCADE,
    Amount       DECIMAL(10,2) NOT NULL,
    Payment_Date DATE          NOT NULL,
    Status       VARCHAR(50)   DEFAULT 'Pending'
);

-- Payment subtype: credit / debit card
CREATE TABLE Credit_Card (
    Payment_ID  INT PRIMARY KEY REFERENCES Payment(Payment_ID) ON DELETE CASCADE,
    Card_Number VARCHAR(20) NOT NULL,
    Target_Date VARCHAR(10) NOT NULL   -- expiry date MM/YY
);

-- Payment subtype: bank wire transfer
CREATE TABLE Bank_Transfer (
    Payment_ID INT PRIMARY KEY REFERENCES Payment(Payment_ID) ON DELETE CASCADE,
    IBAN       VARCHAR(50)  NOT NULL,
    Bank_Name  VARCHAR(100) NOT NULL
);

-- Payment subtype: digital wallet (PayPal, etc.)
CREATE TABLE Digital_Wallet (
    Payment_ID      INT PRIMARY KEY REFERENCES Payment(Payment_ID) ON DELETE CASCADE,
    Wallet_Provider VARCHAR(100) NOT NULL
);

-- Shipping carrier companies
CREATE TABLE Carrier (
    Carrier_ID     SERIAL       PRIMARY KEY,
    Company_Name   VARCHAR(100) NOT NULL,
    Contact_Number VARCHAR(20),
    Track_URL      VARCHAR(500)
);

-- Storage warehouses
CREATE TABLE Warehouse (
    Warehouse_ID SERIAL       PRIMARY KEY,
    Location     VARCHAR(255) NOT NULL,
    Capacity     INT
);

-- One shipment per order
CREATE TABLE Shipment (
    Shipment_ID        SERIAL       PRIMARY KEY,
    Order_ID           INT          NOT NULL UNIQUE REFERENCES Orders(Order_ID)      ON DELETE CASCADE,
    Carrier_ID         INT          NOT NULL       REFERENCES Carrier(Carrier_ID)    ON DELETE RESTRICT,
    Warehouse_ID       INT                         REFERENCES Warehouse(Warehouse_ID) ON DELETE SET NULL,
    Tracking_Number    VARCHAR(100) UNIQUE,
    Shipment_Status    VARCHAR(50),
    Estimated_Delivery DATE,
    Shipping_Date      DATE
);

-- Stock movement log (items in/out of warehouse)
CREATE TABLE Inventory_Log (
    Log_ID           SERIAL      PRIMARY KEY,
    Warehouse_ID     INT         NOT NULL REFERENCES Warehouse(Warehouse_ID) ON DELETE CASCADE,
    Product_ID       INT                  REFERENCES Product(Product_ID)     ON DELETE SET NULL,
    Transaction_Type VARCHAR(20) NOT NULL,   -- 'IN' or 'OUT'
    Date             DATE        NOT NULL
);

-- Customer product reviews
CREATE TABLE Review (
    Review_ID   SERIAL   PRIMARY KEY,
    Person_ID   INT      NOT NULL REFERENCES Customer(Person_ID) ON DELETE CASCADE,
    Product_ID  INT      NOT NULL REFERENCES Product(Product_ID) ON DELETE CASCADE,
    Rating      SMALLINT CHECK (Rating BETWEEN 1 AND 5),
    Comment     TEXT,
    Review_Date DATE
);

-- One wishlist per customer
CREATE TABLE Wishlist (
    Wishlist_ID SERIAL PRIMARY KEY,
    Person_ID   INT    NOT NULL UNIQUE REFERENCES Customer(Person_ID) ON DELETE CASCADE
);

-- Return / refund request linked to an order
CREATE TABLE Return_Request (
    Return_ID       SERIAL      PRIMARY KEY,
    Order_ID        INT         NOT NULL REFERENCES Orders(Order_ID) ON DELETE CASCADE,
    Reason          TEXT        NOT NULL,
    Approval_Status VARCHAR(20) DEFAULT 'Pending'
);

-- Central audit table — all triggers write here
CREATE TABLE Audit_Log (
    Log_ID      SERIAL    PRIMARY KEY,
    Table_Name  VARCHAR(100),
    Operation   VARCHAR(50),
    Description TEXT,
    Timestamp   TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- ============================================================
-- SECTION 2: SEED DATA (Phase 2) — enough rows for all queries
--            to return at least 2 result rows each.
-- ============================================================

-- ---- People ----
INSERT INTO Person (First_Name, Last_Name, Email, Phone) VALUES
  ('Ayse',    'Yilmaz',  'ayse@mail.com',    '05301234567'),
  ('Mehmet',  'Kaya',    'mehmet@mail.com',  '05329876543'),
  ('Zeynep',  'Demir',   'zeynep@mail.com',  '05351112233'),
  ('Ali',     'Celik',   'ali@mail.com',     '05362223344'),
  ('Fatma',   'Arslan',  'fatma@mail.com',   '05373334455'),
  ('Can',     'Ozturk',  'can@mail.com',     '05384445566');

-- ---- Customers ----
INSERT INTO Customer VALUES (1, 150);
INSERT INTO Customer VALUES (2, 320);
INSERT INTO Customer VALUES (3,  80);
INSERT INTO Customer VALUES (4, 500);

-- ---- Employees ----
INSERT INTO Employee (Person_ID, Salary, Hire_Date, Job_Title, SSN) VALUES
  (5, 12000.00, '2022-03-15', 'System Administrator', '111-22-3333'),
  (6,  8500.00, '2023-07-01', 'Support Agent',        '444-55-6666');

INSERT INTO Admin         VALUES (5, 'SuperAdmin');
INSERT INTO Support_Agent VALUES (6, 'Morning');

-- ---- Supplier & Brand ----
INSERT INTO Supplier (Manufacturer) VALUES ('Samsung Electronics TR'), ('Nike Turkey');
INSERT INTO Brand    (Brand_Name)   VALUES ('Samsung'), ('Nike'), ('Apple');
INSERT INTO Brand_Supplied_By VALUES (1, 1), (2, 2), (3, 1);

-- ---- Categories ----
INSERT INTO Category (Category_Name) VALUES
  ('Smartphones'),   -- 1
  ('Laptops'),       -- 2
  ('Running Shoes'), -- 3
  ('T-Shirts');      -- 4

INSERT INTO Electronics VALUES (1, '2 Years');
INSERT INTO Electronics VALUES (2, '3 Years');
INSERT INTO Clothing    VALUES (3, '42', 'Synthetic');
INSERT INTO Clothing    VALUES (4, 'M',  'Cotton');

-- ---- Products ----
INSERT INTO Product (Product_Name, Base_Price, SKU, Category_ID, Brand_ID, Discount) VALUES
  ('Samsung Galaxy S24',    32999.99, 'SKU-S24-128',    1, 1,  5.00),
  ('Samsung Galaxy Tab S9',  9499.00, 'SKU-TABS9-256',  2, 1,  0.00),
  ('Nike Air Zoom Pegasus',  3299.00, 'SKU-NIKE-PEG42', 3, 2, 10.00),
  ('Nike DriFit T-Shirt',     499.00, 'SKU-NIKE-DFIT-M',4, 2,  0.00),
  ('Apple iPhone 15 Pro',   49999.00, 'SKU-IP15P-256',  1, 3, 15.00);

-- ---- Product Images ----
INSERT INTO Product_Image (Product_ID, URL, Alt_Text) VALUES
  (1, 'https://images.samsung.com/s24.jpg',          'Galaxy S24 front'),
  (2, 'https://images.samsung.com/tabs9.jpg',        'Tab S9 front'),
  (3, 'https://images.nike.com/pegasus.jpg',         'Nike Pegasus'),
  (5, 'https://images.apple.com/iphone15pro.jpg',    'iPhone 15 Pro');

-- ---- Accounts ----
INSERT INTO Account (Person_ID, Username, Password_Hash, Last_Login) VALUES
  (1, 'ayse.yilmaz',  'hashed_pw_1', '2026-05-20 09:30:00'),
  (2, 'mehmet.kaya',  'hashed_pw_2', '2026-05-22 14:15:00'),
  (3, 'zeynep.demir', 'hashed_pw_3', '2026-05-28 11:00:00'),
  (4, 'ali.celik',    'hashed_pw_4', '2026-06-01 08:45:00');

-- ---- Addresses ----
INSERT INTO Address (Person_ID, City, Street, Zip_Code, Address_Type) VALUES
  (1, 'Istanbul',  'Bagcilar Mah. No:5',    '34200', 'Shipping'),
  (2, 'Ankara',    'Kizilay Cad. No:12',   '06420', 'Shipping'),
  (3, 'Izmir',     'Karsiyaka Mah. No:3',  '35600', 'Billing'),
  (4, 'Bursa',     'Osmangazi Cad. No:88', '16010', 'Shipping');

-- ---- Shopping Carts ----
INSERT INTO Shopping_Cart (Customer_ID, Created_Date) VALUES
  (1, '2026-05-01'),
  (2, '2026-05-10'),
  (3, '2026-05-15'),
  (4, '2026-05-20');

-- ---- Cart Items ----
INSERT INTO Cart_Item (Cart_ID, Product_ID, Quantity) VALUES
  (1, 1, 1), (1, 3, 2),
  (2, 5, 1),
  (3, 2, 1), (3, 4, 3),
  (4, 1, 2);

-- ---- Warehouse ----
INSERT INTO Warehouse (Warehouse_ID, Location,                    Capacity) VALUES
  (1, 'Istanbul Central Warehouse',   50000),
  (2, 'Ankara Regional Warehouse',    30000);

-- ---- Carrier ----
INSERT INTO Carrier (Carrier_ID, Company_Name,     Contact_Number, Track_URL) VALUES
  (1, 'Yurtici Kargo',  '444 99 99', 'https://yurtici.com/track'),
  (2, 'Aras Kargo',     '444 25 25', 'https://araskargo.com.tr/track');

-- ---- Orders ----
INSERT INTO Orders (Order_ID, Person_ID, Order_Date,   Total_Amount, Order_Status) VALUES
  (1, 1, '2026-05-18', 33998.98, 'Shipped'),
  (2, 2, '2026-05-20', 49999.00, 'Delivered'),
  (3, 3, '2026-05-25',  9499.00, 'Pending'),
  (4, 4, '2026-05-28', 66997.00, 'Shipped'),
  (5, 1, '2026-06-01',  3299.00, 'Pending');

-- ---- Order Items ----
INSERT INTO Order_Item (Order_ID, Product_ID, Quantity, Unit_Price_at_Purchase) VALUES
  (1, 1, 1, 31349.99),  -- Galaxy S24 after 5% discount
  (1, 3, 2,  2969.10),  -- Nike Pegasus x2 after 10% discount
  (2, 5, 1, 42499.15),  -- iPhone 15 Pro after 15%
  (3, 2, 1,  9499.00),
  (4, 1, 2, 31349.99),
  (5, 3, 1,  2969.10);

-- ---- Payments ----
INSERT INTO Payment (Payment_ID, Order_ID, Amount,    Payment_Date, Status) VALUES
  (1, 1, 33998.98, '2026-05-18', 'Completed'),
  (2, 2, 49999.00, '2026-05-20', 'Completed'),
  (3, 3,  9499.00, '2026-05-25', 'Pending'),
  (4, 4, 66997.00, '2026-05-28', 'Completed');

INSERT INTO Credit_Card (Payment_ID, Card_Number,       Target_Date) VALUES
  (1, '4111 1111 1111 1111', '12/28'),
  (4, '5500 0000 0000 0004', '08/27');

INSERT INTO Bank_Transfer (Payment_ID, IBAN,                          Bank_Name) VALUES
  (2, 'TR33 0006 1005 1978 6457 8413 26', 'Garanti BBVA');

INSERT INTO Digital_Wallet (Payment_ID, Wallet_Provider) VALUES
  (3, 'PayPal');

-- ---- Shipments ----
INSERT INTO Shipment (Shipment_ID, Order_ID, Carrier_ID, Warehouse_ID,
                      Tracking_Number, Shipment_Status, Estimated_Delivery, Shipping_Date) VALUES
  (1, 1, 1, 1, 'YK-987654321', 'In Transit', '2026-06-05', '2026-06-02'),
  (2, 2, 2, 2, 'AR-123456789', 'Delivered',  '2026-05-24', '2026-05-21'),
  (3, 4, 1, 1, 'YK-555444333', 'In Transit', '2026-06-07', '2026-06-03');

-- ---- Inventory Log ----
INSERT INTO Inventory_Log (Warehouse_ID, Product_ID, Transaction_Type, Date) VALUES
  (1, 1, 'IN',  '2026-04-01'),
  (1, 2, 'IN',  '2026-04-01'),
  (1, 3, 'IN',  '2026-04-05'),
  (2, 5, 'IN',  '2026-04-10'),
  (1, 1, 'OUT', '2026-05-18'),
  (2, 5, 'OUT', '2026-05-20');

-- ---- Reviews ----
-- Only customers with 'Shipped' or 'Delivered' orders may review (Trigger 5 allows these)
INSERT INTO Review (Person_ID, Product_ID, Rating, Comment, Review_Date) VALUES
  (1, 1, 5, 'Excellent phone, very fast!',              '2026-06-01'),
  (1, 3, 4, 'Very comfortable for running.',            '2026-06-02'),
  (2, 5, 5, 'Best iPhone ever, worth every lira!',      '2026-05-25'),
  (4, 1, 4, 'Great screen, battery life is very good.', '2026-06-03');

-- ---- Wishlists ----
INSERT INTO Wishlist (Person_ID) VALUES (1), (2), (3);

-- ---- Return Requests ----
INSERT INTO Return_Request (Order_ID, Reason, Approval_Status) VALUES
  (1, 'Received wrong colour variant.', 'Pending'),
  (3, 'Product arrived damaged.',       'Approved');


-- ============================================================
-- SECTION 3: USER-DEFINED FUNCTIONS (Phase 3 — Requirement 2)
-- ============================================================

-- ----------------------------------------------------------
-- FUNCTION 1 (Scalar UDF): fn_CalculateNetPrice
-- Purpose : Returns the final price of a product after its
--           percentage discount is applied.
-- Input   : p_Product_ID  — the product to look up
-- Returns : DECIMAL(10,2) — net price
-- ----------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_CalculateNetPrice(p_Product_ID INT)
RETURNS DECIMAL(10,2) AS $$
DECLARE
    v_Base_Price DECIMAL(10,2);
    v_Discount   DECIMAL(5,2);
BEGIN
    SELECT Base_Price, Discount
      INTO v_Base_Price, v_Discount
      FROM Product
     WHERE Product_ID = p_Product_ID;

    IF NOT FOUND THEN
        RETURN NULL;   -- product does not exist
    END IF;

    RETURN ROUND(v_Base_Price - (v_Base_Price * (v_Discount / 100.00)), 2);
END;
$$ LANGUAGE plpgsql;


-- ----------------------------------------------------------
-- FUNCTION 2 (Table-Valued UDF): fn_GetCustomerOrders
-- Purpose : Returns the full order history of a customer.
-- Input   : p_Customer_ID — the customer's Person_ID
-- Returns : Table rows (Order_ID, Order_Date, Total_Amount,
--           Order_Status)
-- ----------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_GetCustomerOrders(p_Customer_ID INT)
RETURNS TABLE(
    Order_ID     INT,
    Order_Date   DATE,
    Total_Amount DECIMAL(10,2),
    Order_Status VARCHAR(50)
) AS $$
BEGIN
    RETURN QUERY
        SELECT o.Order_ID, o.Order_Date, o.Total_Amount, o.Order_Status
          FROM Orders o
         WHERE o.Person_ID = p_Customer_ID
         ORDER BY o.Order_Date DESC;
END;
$$ LANGUAGE plpgsql;


-- ============================================================
-- SECTION 4: STORED PROCEDURES (Phase 3 — Requirement 3)
-- ============================================================

-- ----------------------------------------------------------
-- PROCEDURE 1: sp_BulkRestockWarehouse
-- Purpose  : Logs an array of product IDs into the
--            Inventory_Log as a batch stock movement.
-- Params   : p_Warehouse_ID     — target warehouse
--            p_Product_IDs      — integer array of products
--            p_Transaction_Type — 'IN' or 'OUT'
-- Logic    : FOREACH loop; each iteration inserts one log row.
-- ----------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_BulkRestockWarehouse(
    p_Warehouse_ID     INT,
    p_Product_IDs      INT[],
    p_Transaction_Type VARCHAR(20)
) AS $$
DECLARE
    v_Prod_ID INT;
BEGIN
    IF p_Transaction_Type NOT IN ('IN', 'OUT') THEN
        RAISE EXCEPTION 'Invalid transaction type: %. Use IN or OUT.', p_Transaction_Type;
    END IF;

    FOREACH v_Prod_ID IN ARRAY p_Product_IDs
    LOOP
        INSERT INTO Inventory_Log (Warehouse_ID, Product_ID, Transaction_Type, Date)
        VALUES (p_Warehouse_ID, v_Prod_ID, p_Transaction_Type, CURRENT_DATE);
    END LOOP;

    RAISE NOTICE 'Bulk restock completed: % product(s) logged as % in Warehouse %.', 
                 ARRAY_LENGTH(p_Product_IDs, 1), p_Transaction_Type, p_Warehouse_ID;
END;
$$ LANGUAGE plpgsql;


-- ----------------------------------------------------------
-- PROCEDURE 2: sp_ApplyLoyaltyPoints
-- Purpose  : Adds or deducts loyalty points for a customer.
--            Prevents the balance going negative.
-- Params   : p_Customer_ID  — target customer
--            p_Points_Delta — positive to add, negative to deduct
-- ----------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_ApplyLoyaltyPoints(
    p_Customer_ID  INT,
    p_Points_Delta INT
) AS $$
DECLARE
    v_Current_Points INT;
BEGIN
    SELECT Loyalty_Points
      INTO v_Current_Points
      FROM Customer
     WHERE Person_ID = p_Customer_ID;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Customer % not found.', p_Customer_ID;
    END IF;

    IF (v_Current_Points + p_Points_Delta) < 0 THEN
        RAISE EXCEPTION 'Insufficient loyalty points. Current: %, Requested deduction: %.',
                        v_Current_Points, ABS(p_Points_Delta);
    END IF;

    UPDATE Customer
       SET Loyalty_Points = Loyalty_Points + p_Points_Delta
     WHERE Person_ID = p_Customer_ID;

    RAISE NOTICE 'Customer % loyalty points updated: % -> %.',
                 p_Customer_ID,
                 v_Current_Points,
                 v_Current_Points + p_Points_Delta;
END;
$$ LANGUAGE plpgsql;


-- ============================================================
-- SECTION 5: TRIGGERS (Phase 3 — Requirement 4)
-- ============================================================

-- ----------------------------------------------------------
-- TRIGGER 1: trg_AfterProductPriceUpdate
-- Event    : AFTER UPDATE on Product
-- Purpose  : Auditing — logs every Base_Price change to
--            Audit_Log with old and new values.
-- ----------------------------------------------------------
CREATE OR REPLACE FUNCTION tg_fn_AuditPriceChanges()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.Base_Price <> NEW.Base_Price THEN
        INSERT INTO Audit_Log (Table_Name, Operation, Description)
        VALUES (
            'Product',
            'UPDATE',
            'Product ID ' || NEW.Product_ID ||
            ' price changed from ' || OLD.Base_Price ||
            ' to ' || NEW.Base_Price
        );
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_AfterProductPriceUpdate
AFTER UPDATE ON Product
FOR EACH ROW EXECUTE FUNCTION tg_fn_AuditPriceChanges();


-- ----------------------------------------------------------
-- TRIGGER 2: trg_AfterOrderStatusUpdate
-- Event    : AFTER UPDATE on Orders
-- Purpose  : Auditing — logs every Order_Status transition
--            so the full status history is traceable.
-- ----------------------------------------------------------
CREATE OR REPLACE FUNCTION tg_fn_AuditOrderStatus()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.Order_Status IS DISTINCT FROM NEW.Order_Status THEN
        INSERT INTO Audit_Log (Table_Name, Operation, Description)
        VALUES (
            'Orders',
            'UPDATE',
            'Order ' || NEW.Order_ID ||
            ' status changed from ' || COALESCE(OLD.Order_Status, 'NULL') ||
            ' to ' || NEW.Order_Status
        );
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_AfterOrderStatusUpdate
AFTER UPDATE ON Orders
FOR EACH ROW EXECUTE FUNCTION tg_fn_AuditOrderStatus();


-- ----------------------------------------------------------
-- TRIGGER 3: trg_BeforeCartItemInsert
-- Event    : BEFORE INSERT OR UPDATE on Cart_Item
-- Purpose  : Business rule enforcement — quantity must be
--            at least 1; rejects invalid rows before write.
-- ----------------------------------------------------------
CREATE OR REPLACE FUNCTION tg_fn_EnforceCartQuantity()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.Quantity <= 0 THEN
        RAISE EXCEPTION
            'Validation Error: Cart item quantity must be >= 1. Received: %.',
            NEW.Quantity;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_BeforeCartItemInsert
BEFORE INSERT OR UPDATE ON Cart_Item
FOR EACH ROW EXECUTE FUNCTION tg_fn_EnforceCartQuantity();


-- ----------------------------------------------------------
-- TRIGGER 4: trg_AfterReturnRequestInsert
-- Event    : AFTER INSERT on Return_Request
-- Purpose  : Auditing — automatically records every new
--            return request in Audit_Log for support staff.
-- ----------------------------------------------------------
CREATE OR REPLACE FUNCTION tg_fn_LogReturnRequests()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO Audit_Log (Table_Name, Operation, Description)
    VALUES (
        'Return_Request',
        'INSERT',
        'New return request (ID: ' || NEW.Return_ID ||
        ') filed for Order: ' || NEW.Order_ID ||
        ' — Reason: ' || LEFT(NEW.Reason, 80)
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_AfterReturnRequestInsert
AFTER INSERT ON Return_Request
FOR EACH ROW EXECUTE FUNCTION tg_fn_LogReturnRequests();


-- ----------------------------------------------------------
-- TRIGGER 5: trg_BeforeReviewInsert
-- Event    : BEFORE INSERT on Review
-- Purpose  : Anti-fraud / business rule — a customer may
--            only post a review if they have at least one
--            order in 'Shipped' OR 'Delivered' status.
-- ----------------------------------------------------------
CREATE OR REPLACE FUNCTION tg_fn_SecureProductReview()
RETURNS TRIGGER AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
          FROM Orders
         WHERE Person_ID   = NEW.Person_ID
           AND Order_Status IN ('Shipped', 'Delivered')
    ) THEN
        RAISE EXCEPTION
            'Review rejected: Customer % has no verified shipped/delivered order.',
            NEW.Person_ID;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_BeforeReviewInsert
BEFORE INSERT ON Review
FOR EACH ROW EXECUTE FUNCTION tg_fn_SecureProductReview();


-- ============================================================
-- SECTION 6: COMPLEX SQL QUERIES (Phase 3 — Requirement 1)
-- ============================================================

-- ----------------------------------------------------------
-- QUERY 1: TOP 3 HIGHEST-SPENDING CUSTOMERS
-- Techniques: INNER JOIN (Person ↔ Customer ↔ Orders),
--             Aggregation (SUM), GROUP BY, ORDER BY DESC, LIMIT
-- Expected  : At least 2 rows (customers 1, 2, 4 each have paid
--             orders, so all three will appear)
-- ----------------------------------------------------------
SELECT
    p.Person_ID,
    p.First_Name || ' ' || p.Last_Name AS Customer_Name,
    SUM(o.Total_Amount)                AS Total_Money_Spent
FROM Person  p
INNER JOIN Customer c ON p.Person_ID  = c.Person_ID
INNER JOIN Orders   o ON c.Person_ID  = o.Person_ID
GROUP BY p.Person_ID, p.First_Name, p.Last_Name
ORDER BY Total_Money_Spent DESC
LIMIT 3;


-- ----------------------------------------------------------
-- QUERY 2: PRODUCT AVERAGE RATINGS AND REVIEW COUNTS
-- Techniques: LEFT OUTER JOIN (Product ↔ Review),
--             Aggregation (AVG, COUNT), GROUP BY, HAVING,
--             COALESCE to handle products with no reviews
-- Expected  : Returns all 5 products; HAVING keeps those
--             with avg >= 4.0 OR zero reviews (unreviewed)
-- ----------------------------------------------------------
SELECT
    p.Product_ID,
    p.Product_Name,
    ROUND(COALESCE(AVG(r.Rating), 0), 2)  AS Avg_Rating,
    COUNT(r.Review_ID)                     AS Total_Reviews
FROM Product p
LEFT OUTER JOIN Review r ON p.Product_ID = r.Product_ID
GROUP BY p.Product_ID, p.Product_Name
HAVING COALESCE(AVG(r.Rating), 0) >= 4.0
    OR COUNT(r.Review_ID) = 0
ORDER BY Avg_Rating DESC, Total_Reviews DESC;


-- ----------------------------------------------------------
-- QUERY 3: INVENTORY LOGS FROM HIGH-CAPACITY WAREHOUSES
-- Techniques: Subquery in WHERE (IN),
--             comparison against aggregate threshold
-- Expected  : Both warehouses exceed 10 000 capacity so all
--             log rows (6 rows) are returned.
-- ----------------------------------------------------------
SELECT
    il.Log_ID,
    il.Product_ID,
    il.Transaction_Type,
    il.Date,
    w.Location         AS Warehouse_Location,
    w.Capacity
FROM Inventory_Log il
JOIN Warehouse w ON il.Warehouse_ID = w.Warehouse_ID
WHERE il.Warehouse_ID IN (
    SELECT Warehouse_ID
      FROM Warehouse
     WHERE Capacity > 10000
)
ORDER BY il.Date;


-- ----------------------------------------------------------
-- QUERY 4: FULL SHIPPING & CARRIER MATRIX
-- Techniques: Multiple INNER JOINs
--             (Orders ↔ Shipment ↔ Carrier ↔ Warehouse),
--             shows tracking and estimated delivery
-- Expected  : 3 rows (orders 1, 2, 4 have shipments)
-- ----------------------------------------------------------
SELECT
    o.Order_ID,
    p.First_Name || ' ' || p.Last_Name AS Customer_Name,
    s.Tracking_Number,
    c.Company_Name                      AS Carrier_Name,
    s.Shipment_Status,
    s.Estimated_Delivery,
    w.Location                          AS Warehouse_Location
FROM Orders   o
JOIN Person   p  ON o.Person_ID    = p.Person_ID
JOIN Shipment s  ON o.Order_ID     = s.Order_ID
JOIN Carrier  c  ON s.Carrier_ID   = c.Carrier_ID
JOIN Warehouse w ON s.Warehouse_ID = w.Warehouse_ID
ORDER BY o.Order_ID;

-- ----------------------------------------------------------
-- QUERY 5: PRODUCTS PRICED ABOVE THEIR CATEGORY AVERAGE
-- Techniques: Derived-table subquery in FROM clause,
--             JOIN, comparison in WHERE
-- Expected  : Products whose individual price exceeds the
--             mean of their own category (Galaxy S24 and
--             iPhone 15 Pro both exceed Smartphones avg)
-- ----------------------------------------------------------
SELECT
    p.Product_ID,
    p.Product_Name,
    p.Base_Price,
    cat.Avg_Category_Price,
    ROUND(p.Base_Price - cat.Avg_Category_Price, 2) AS Price_Above_Avg
FROM Product p
JOIN (
    SELECT Category_ID, ROUND(AVG(Base_Price), 2) AS Avg_Category_Price
      FROM Product
     GROUP BY Category_ID
) cat ON p.Category_ID = cat.Category_ID
WHERE p.Base_Price > cat.Avg_Category_Price
ORDER BY Price_Above_Avg DESC;

-- ============================================================
-- SECTION 7: TEST CASES — FUNCTIONS
-- ============================================================

-- TEST 7.1 — fn_CalculateNetPrice: Galaxy S24 (5% off)
-- Expected: 32999.99 * 0.95 = 31349.99
SELECT fn_CalculateNetPrice(1) AS Net_Price_Galaxy_S24;

-- TEST 7.2 — fn_CalculateNetPrice: iPhone 15 Pro (15% off)
-- Expected: 49999.00 * 0.85 = 42499.15
SELECT fn_CalculateNetPrice(5) AS Net_Price_iPhone15Pro;

-- TEST 7.3 — fn_GetCustomerOrders: Customer 1 (Ayse — 2 orders)
-- Expected: orders 1 and 5
SELECT * FROM fn_GetCustomerOrders(1);

-- TEST 7.4 — fn_GetCustomerOrders: Customer 2 (Mehmet — 1 order)
-- Expected: order 2
SELECT * FROM fn_GetCustomerOrders(2);


-- ============================================================
-- SECTION 8: TEST CASES — STORED PROCEDURES
-- ============================================================

-- TEST 8.1 — sp_BulkRestockWarehouse: Add 3 products to Warehouse 1
CALL sp_BulkRestockWarehouse(1, ARRAY[1, 2, 3], 'IN');

-- Verify: 3 new rows with today's date and type 'IN'
SELECT * FROM Inventory_Log WHERE Transaction_Type = 'IN' ORDER BY Log_ID DESC LIMIT 3;


-- TEST 8.2 — sp_BulkRestockWarehouse: Remove 2 products from Warehouse 2
CALL sp_BulkRestockWarehouse(2, ARRAY[4, 5], 'OUT');

-- Verify: 2 new rows with today's date and type 'OUT'
SELECT * FROM Inventory_Log WHERE Transaction_Type = 'OUT' ORDER BY Log_ID DESC LIMIT 2;


-- TEST 8.3 — sp_ApplyLoyaltyPoints: Add 50 points to Customer 1
-- Before: 150 → After: 200
CALL sp_ApplyLoyaltyPoints(1, 50);
SELECT Person_ID, Loyalty_Points FROM Customer WHERE Person_ID = 1;


-- TEST 8.4 — sp_ApplyLoyaltyPoints: Add 100 points to Customer 3
-- Before: 80 → After: 180
CALL sp_ApplyLoyaltyPoints(3, 100);
SELECT Person_ID, Loyalty_Points FROM Customer WHERE Person_ID = 3;


-- ============================================================
-- SECTION 9: TEST CASES — TRIGGERS
-- ============================================================

-- ---- TRIGGER 1 & 2: Audit logging ----

-- TEST 9.1 — Update Galaxy S24 price (Trigger 1 fires)
UPDATE Product SET Base_Price = 29999.00 WHERE Product_ID = 1;

-- TEST 9.2 — Update Samsung Tab S9 price (Trigger 1 fires again)
UPDATE Product SET Base_Price = 8999.00 WHERE Product_ID = 2;

-- TEST 9.3 — Advance Order 3 from Pending → Processing (Trigger 2 fires)
UPDATE Orders SET Order_Status = 'Processing' WHERE Order_ID = 3;

-- TEST 9.4 — Advance Order 3 from Processing → Shipped (Trigger 2 fires again)
UPDATE Orders SET Order_Status = 'Shipped' WHERE Order_ID = 3;

-- Verify Audit_Log: should show at least 4 rows (2 price + 2 status changes)
SELECT * FROM Audit_Log ORDER BY Log_ID;


-- ---- TRIGGER 3: Cart quantity validation ----

-- TEST 9.5 — Valid insert (Quantity = 3) — should SUCCEED
INSERT INTO Cart_Item (Cart_ID, Product_ID, Quantity) VALUES (1, 5, 3);
SELECT * FROM Cart_Item WHERE Cart_ID = 1 ORDER BY Cart_Item_ID DESC LIMIT 1;

-- TEST 9.6 — Invalid insert (Quantity = 0) — should raise EXCEPTION
--            Wrapped in a DO block so the script continues afterwards.
DO $$
BEGIN
    INSERT INTO Cart_Item (Cart_ID, Product_ID, Quantity) VALUES (2, 2, 0);
    RAISE NOTICE 'TEST 9.6 FAILED: exception was not raised.';
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'TEST 9.6 PASSED — Trigger 3 correctly rejected Quantity=0. Error: %', SQLERRM;
END;
$$;


-- ---- TRIGGER 4: Return request audit ----

-- TEST 9.7 — Insert a new return request (Trigger 4 fires automatically)
INSERT INTO Return_Request (Order_ID, Reason, Approval_Status)
VALUES (2, 'Customer changed their mind.', 'Pending');

-- Verify: Audit_Log now contains the return entry
SELECT * FROM Audit_Log WHERE Table_Name = 'Return_Request' ORDER BY Log_ID;


-- ---- TRIGGER 5: Review anti-fraud ----

-- TEST 9.8 — Customer 4 (Ali Celik, has a Shipped order) tries to review
--            iPhone 15 Pro — should SUCCEED
INSERT INTO Review (Person_ID, Product_ID, Rating, Comment, Review_Date)
VALUES (4, 5, 5, 'Amazing phone, very fast delivery.', CURRENT_DATE);
SELECT * FROM Review WHERE Person_ID = 4 ORDER BY Review_ID DESC LIMIT 1;

-- TEST 9.9 — Customer 3 (Zeynep Demir) had only a 'Pending' order before 9.4
--            but after TEST 9.4 her order is now 'Shipped', so she CAN review.
INSERT INTO Review (Person_ID, Product_ID, Rating, Comment, Review_Date)
VALUES (3, 2, 4, 'Good tablet, battery is decent.', CURRENT_DATE);
SELECT * FROM Review WHERE Person_ID = 3 ORDER BY Review_ID DESC LIMIT 1;

-- TEST 9.10 — A customer with NO shipped order tries to review — should FAIL
--             We insert a temporary Person/Customer and attempt a review.
DO $$
BEGIN
    INSERT INTO Person   (First_Name, Last_Name, Email, Phone)
    VALUES ('Test', 'NoOrder', 'noorder@test.com', '05399999999');

    INSERT INTO Customer VALUES (
        (SELECT Person_ID FROM Person WHERE Email = 'noorder@test.com'),
        0
    );

    INSERT INTO Review (Person_ID, Product_ID, Rating, Comment, Review_Date)
    VALUES (
        (SELECT Person_ID FROM Person WHERE Email = 'noorder@test.com'),
        1, 3, 'I have not bought this.', CURRENT_DATE
    );
    RAISE NOTICE 'TEST 9.10 FAILED: exception was not raised.';
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'TEST 9.10 PASSED — Trigger 5 correctly blocked the fraudulent review. Error: %', SQLERRM;
END;
$$;


-- ============================================================
-- END OF SCRIPT
-- ============================================================
