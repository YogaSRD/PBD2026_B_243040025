---------------------------------------------------------------------
-- Script Database Praktikum Pemrograman Basis Data
-- Modul V - RETRIVAL DATA (SELECT - ADVANCED QUERY)
--
-- Database : PBDModul5
-- Schema   : dbo (sesuai nama tabel persis di PDF Modul V)
-- Tables   : Category, Product, ProductInventory, Customer,
--            SalesPerson, SalesOrder, SalesOrderDetail
-- Supported: SQL Server 2012+ (SSMS / DataGrip / Docker SQL Server)
---------------------------------------------------------------------

USE master;
GO

IF DB_ID(N'PBDModul5') IS NOT NULL
BEGIN
    ALTER DATABASE PBDModul5 SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE PBDModul5;
END
GO

CREATE DATABASE PBDModul5;
GO

USE PBDModul5;
GO

---------------------------------------------------------------------
-- Create Tables (schema dbo)
---------------------------------------------------------------------

-- 1. Category (Hierarki untuk Latihan 8 Recursive CTE & referensi Product)
CREATE TABLE dbo.Category
(
    ID       INT          NOT NULL,
    ParentID INT          NULL,
    Name     NVARCHAR(50) NOT NULL,
    CONSTRAINT PK_Category PRIMARY KEY CLUSTERED (ID),
    CONSTRAINT FK_Category_Parent FOREIGN KEY (ParentID) REFERENCES dbo.Category(ID)
);

-- 2. Product
CREATE TABLE dbo.Product
(
    ProductID         INT          NOT NULL IDENTITY(1, 1),
    Name              NVARCHAR(50) NOT NULL,
    Color             NVARCHAR(15) NULL,
    ListPrice         MONEY        NOT NULL CONSTRAINT DF_Product_ListPrice DEFAULT (0.00),
    ProductCategoryID INT          NULL,
    CONSTRAINT PK_Product PRIMARY KEY CLUSTERED (ProductID),
    CONSTRAINT FK_Product_Category FOREIGN KEY (ProductCategoryID) REFERENCES dbo.Category(ID),
    CONSTRAINT CK_Product_ListPrice CHECK (ListPrice >= 0.00)
);

-- 3. ProductInventory (untuk Latihan 13 CUBE)
CREATE TABLE dbo.ProductInventory
(
    ProductID  INT      NOT NULL,
    LocationID SMALLINT NOT NULL,
    Quantity   SMALLINT NOT NULL,
    CONSTRAINT PK_ProductInventory PRIMARY KEY CLUSTERED (ProductID, LocationID),
    CONSTRAINT FK_ProductInventory_Product FOREIGN KEY (ProductID) REFERENCES dbo.Product(ProductID),
    CONSTRAINT CK_ProductInventory_Quantity CHECK (Quantity >= 0)
);

-- 4. Customer
CREATE TABLE dbo.Customer
(
    CustomerID  INT NOT NULL IDENTITY(1, 1),
    PersonID    INT NULL,
    TerritoryID INT NOT NULL,
    CONSTRAINT PK_Customer PRIMARY KEY CLUSTERED (CustomerID)
);

-- 5. SalesPerson (untuk Latihan 5 & 17 RANK PARTITION BY)
CREATE TABLE dbo.SalesPerson
(
    SalesPersonID INT   NOT NULL IDENTITY(1, 1),
    TerritoryID   INT   NOT NULL,
    SalesYTD      MONEY NOT NULL CONSTRAINT DF_SalesPerson_SalesYTD DEFAULT (0.00),
    CONSTRAINT PK_SalesPerson PRIMARY KEY CLUSTERED (SalesPersonID)
);

-- 6. SalesOrder
CREATE TABLE dbo.SalesOrder
(
    SalesOrderID  INT      NOT NULL IDENTITY(43659, 1),
    OrderDate     DATETIME NOT NULL,
    CustomerID    INT      NOT NULL,
    SalesPersonID INT      NULL,
    TerritoryID   INT      NOT NULL,
    TotalDue      MONEY    NOT NULL,
    CONSTRAINT PK_SalesOrder PRIMARY KEY CLUSTERED (SalesOrderID),
    CONSTRAINT FK_SalesOrder_Customer FOREIGN KEY (CustomerID) REFERENCES dbo.Customer(CustomerID),
    CONSTRAINT FK_SalesOrder_SalesPerson FOREIGN KEY (SalesPersonID) REFERENCES dbo.SalesPerson(SalesPersonID)
);

CREATE NONCLUSTERED INDEX IX_SalesOrder_OrderDate ON dbo.SalesOrder(OrderDate);
CREATE NONCLUSTERED INDEX IX_SalesOrder_CustomerID ON dbo.SalesOrder(CustomerID);

-- 7. SalesOrderDetail
CREATE TABLE dbo.SalesOrderDetail
(
    SalesOrderID       INT      NOT NULL,
    SalesOrderDetailID INT      NOT NULL IDENTITY(1, 1),
    ProductID          INT      NOT NULL,
    OrderQty           SMALLINT NOT NULL,
    UnitPrice          MONEY    NOT NULL,
    LineTotal          AS (ISNULL(UnitPrice * OrderQty, 0.0)),
    CONSTRAINT PK_SalesOrderDetail PRIMARY KEY CLUSTERED (SalesOrderID, SalesOrderDetailID),
    CONSTRAINT FK_SalesOrderDetail_SalesOrder FOREIGN KEY (SalesOrderID) REFERENCES dbo.SalesOrder(SalesOrderID),
    CONSTRAINT FK_SalesOrderDetail_Product FOREIGN KEY (ProductID) REFERENCES dbo.Product(ProductID),
    CONSTRAINT CK_SalesOrderDetail_OrderQty CHECK (OrderQty > 0)
);
GO

---------------------------------------------------------------------
-- Populate Tables
---------------------------------------------------------------------
SET NOCOUNT ON;

-- Populate Category
INSERT INTO dbo.Category (ID, ParentID, Name) VALUES (1, NULL, N'Bikes');
INSERT INTO dbo.Category (ID, ParentID, Name) VALUES (2, NULL, N'Components');
INSERT INTO dbo.Category (ID, ParentID, Name) VALUES (3, NULL, N'Clothing');
INSERT INTO dbo.Category (ID, ParentID, Name) VALUES (4, NULL, N'Accessories');
INSERT INTO dbo.Category (ID, ParentID, Name) VALUES (5, 1, N'Road Bikes');
INSERT INTO dbo.Category (ID, ParentID, Name) VALUES (6, 1, N'Mountain Bikes');
INSERT INTO dbo.Category (ID, ParentID, Name) VALUES (7, 1, N'Touring Bikes');
INSERT INTO dbo.Category (ID, ParentID, Name) VALUES (8, 2, N'Frames');
INSERT INTO dbo.Category (ID, ParentID, Name) VALUES (9, 2, N'Drivetrain');
INSERT INTO dbo.Category (ID, ParentID, Name) VALUES (10, 3, N'Jerseys & Shorts');
INSERT INTO dbo.Category (ID, ParentID, Name) VALUES (11, 4, N'Helmets & Gear');
INSERT INTO dbo.Category (ID, ParentID, Name) VALUES (12, 5, N'Road Racing Bikes');
INSERT INTO dbo.Category (ID, ParentID, Name) VALUES (13, 6, N'Trail Mountain Bikes');
INSERT INTO dbo.Category (ID, ParentID, Name) VALUES (14, 8, N'Carbon Frames');
GO

-- Populate Product
SET IDENTITY_INSERT dbo.Product ON;
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (1, N'Road-150 Red, 62', N'Red', 3578.27, 1);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (2, N'Road-150 Black, 56', N'Black', 3578.27, 1);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (3, N'Mountain-100 Silver, 44', N'Silver', 3399.99, 1);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (4, N'Mountain-100 Black, 42', N'Black', 3374.99, 1);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (5, N'Road-250 Red, 52', N'Red', 2443.35, 1);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (6, N'Road-250 Black, 48', N'Black', 2443.35, 1);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (7, N'Touring-1000 Blue, 50', N'Blue', 2384.07, 1);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (8, N'Touring-1000 Yellow, 54', N'Yellow', 2384.07, 1);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (9, N'Mountain-200 Silver, 46', N'Silver', 2319.99, 1);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (10, N'Mountain-200 Black, 38', N'Black', 2294.99, 1);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (11, N'Road-350-W Yellow, 44', N'Yellow', 1700.99, 1);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (12, N'Road-450 Red, 58', N'Red', 1457.99, 1);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (13, N'Touring-2000 Blue, 46', N'Blue', 1214.85, 1);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (14, N'Road-550-W Yellow, 42', N'Yellow', 1120.49, 1);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (15, N'Road-650 Red, 60', N'Red', 782.99, 1);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (16, N'Mountain-400-W Silver, 40', N'Silver', 769.49, 1);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (17, N'Touring-3000 Blue, 54', N'Blue', 742.35, 1);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (18, N'Road-750 Black, 52', N'Black', 539.99, 1);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (19, N'HL Road Frame - Red, 58', N'Red', 1431.50, 2);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (20, N'HL Road Frame - Black, 62', N'Black', 1431.50, 2);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (21, N'HL Mountain Frame - Silver, 42', N'Silver', 1364.50, 2);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (22, N'HL Touring Frame - Blue, 46', N'Blue', 1003.91, 2);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (23, N'ML Road Frame - Red, 44', N'Red', 594.83, 2);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (24, N'HL Crankset', N'Silver', 404.99, 2);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (25, N'ML Mountain Frame - Silver, 38', N'Silver', 364.09, 2);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (26, N'LL Road Frame - Black, 52', N'Black', 337.22, 2);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (27, N'LL Touring Frame - Blue, 50', N'Blue', 333.42, 2);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (28, N'ML Crankset', N'Silver', 256.49, 2);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (29, N'Rear Derailleur', N'Silver', 121.46, 2);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (30, N'Adjustable Race', NULL, 0.00, 2);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (31, N'Bearing Ball', NULL, 0.00, 2);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (32, N'Chainring Bolts', NULL, 0.00, 2);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (33, N'Flat Washer 1', NULL, 0.00, 2);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (34, N'Men''s Bib-Shorts, M', N'Black', 89.99, 3);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (35, N'Men''s Bib-Shorts, L', N'Black', 89.99, 3);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (36, N'Women''s Tights, M', N'Multi', 74.99, 3);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (37, N'Classic Vest, S', N'Blue', 63.50, 3);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (38, N'Classic Vest, M', N'Blue', 63.50, 3);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (39, N'Short-Sleeve Classic Jersey, M', N'Yellow', 53.99, 3);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (40, N'Short-Sleeve Classic Jersey, L', N'Yellow', 53.99, 3);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (41, N'Long-Sleeve Logo Jersey, M', N'Red', 49.99, 3);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (42, N'Long-Sleeve Logo Jersey, L', N'Red', 49.99, 3);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (43, N'Half-Finger Gloves, M', N'Black', 24.49, 3);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (44, N'Half-Finger Gloves, L', N'Black', 24.49, 3);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (45, N'Mountain Bike Socks, M', N'White', 9.50, 3);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (46, N'AWC Logo Cap', N'Multi', 8.99, 3);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (47, N'All-Purpose Bike Stand', N'Grey', 159.00, 4);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (48, N'Touring-Panniers, Large', N'Grey', 125.00, 4);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (49, N'Hitch Rack - 4-Bike', N'Grey', 120.00, 4);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (50, N'Sport-100 Helmet, Red', N'Red', 34.99, 4);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (51, N'Sport-100 Helmet, Blue', N'Blue', 34.99, 4);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (52, N'HL Road Tire', NULL, 32.60, 4);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (53, N'Carbon Fiber Water Bottle Cage', N'Black', 45.00, 4);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (54, N'GPS Bike Computer Pro', N'Black', 299.99, 4);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (55, N'Hydraulic Disc Brake Kit', N'Silver', 185.00, 2);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (56, N'Thermal Winter Cycling Jacket', N'Yellow', 149.99, 3);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (57, N'Ultralight Aero Helmet, Blue', N'Blue', 179.99, 4);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (58, N'Folding Repair Workstand', N'Red', 210.00, 4);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (59, N'Titanium Pedal Set', N'Silver', 165.00, 2);
INSERT INTO dbo.Product (ProductID, Name, Color, ListPrice, ProductCategoryID) VALUES (60, N'Reflective Rain Poncho', N'Yellow', 39.99, 3);
SET IDENTITY_INSERT dbo.Product OFF;
GO

-- Populate ProductInventory
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (1, 1, 247);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (1, 2, 141);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (1, 3, 150);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (2, 1, 189);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (2, 2, 218);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (2, 4, 78);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (3, 1, 104);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (3, 3, 173);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (3, 4, 177);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (4, 2, 141);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (4, 3, 112);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (4, 4, 103);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (5, 1, 239);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (5, 2, 27);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (5, 3, 139);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (5, 4, 100);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (6, 1, 135);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (6, 2, 195);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (6, 3, 244);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (7, 1, 152);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (7, 2, 157);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (7, 4, 26);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (8, 1, 59);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (8, 3, 242);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (8, 4, 72);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (9, 2, 101);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (9, 3, 96);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (9, 4, 84);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (10, 1, 19);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (10, 2, 247);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (10, 3, 47);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (10, 4, 227);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (11, 1, 47);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (11, 2, 154);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (11, 3, 30);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (12, 1, 121);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (12, 2, 224);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (12, 4, 76);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (13, 1, 111);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (13, 3, 117);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (13, 4, 96);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (14, 2, 52);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (14, 3, 46);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (14, 4, 109);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (15, 1, 79);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (15, 2, 235);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (15, 3, 46);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (15, 4, 181);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (16, 1, 162);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (16, 2, 133);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (16, 3, 183);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (17, 1, 126);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (17, 2, 114);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (17, 4, 71);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (18, 1, 23);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (18, 3, 222);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (18, 4, 54);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (19, 2, 50);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (19, 3, 77);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (19, 4, 43);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (20, 1, 148);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (20, 2, 226);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (20, 3, 89);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (20, 4, 154);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (21, 1, 176);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (21, 2, 111);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (21, 3, 204);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (22, 1, 207);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (22, 2, 244);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (22, 4, 157);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (23, 1, 169);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (23, 3, 22);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (23, 4, 145);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (24, 2, 168);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (24, 3, 140);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (24, 4, 187);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (25, 1, 88);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (25, 2, 213);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (25, 3, 162);
INSERT INTO dbo.ProductInventory (ProductID, LocationID, Quantity) VALUES (25, 4, 113);
GO

-- Populate Customer
SET IDENTITY_INSERT dbo.Customer ON;
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (1, 1001, 1);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (2, 1002, 2);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (3, 1003, 3);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (4, 1004, 4);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (5, 1005, 1);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (6, 1006, 2);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (7, 1007, 3);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (8, 1008, 4);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (9, 1009, 1);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (10, 1010, 2);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (11, 1011, 3);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (12, 1012, 4);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (13, 1013, 1);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (14, 1014, 2);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (15, 1015, 3);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (16, 1016, 4);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (17, 1017, 1);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (18, 1018, 2);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (19, 1019, 3);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (20, 1020, 4);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (21, 1021, 1);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (22, 1022, 2);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (23, 1023, 3);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (24, 1024, 4);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (25, 1025, 1);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (26, 1026, 2);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (27, 1027, 3);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (28, 1028, 4);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (29, 1029, 1);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (30, 1030, 2);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (31, 1031, 3);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (32, 1032, 4);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (33, 1033, 1);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (34, 1034, 2);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (35, 1035, 3);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (36, 1036, 4);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (37, 1037, 1);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (38, 1038, 2);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (39, 1039, 3);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (40, 1040, 4);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (41, 1041, 1);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (42, 1042, 2);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (43, 1043, 3);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (44, 1044, 4);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (45, 1045, 1);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (46, 1046, 2);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (47, 1047, 3);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (48, 1048, 4);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (49, 1049, 1);
INSERT INTO dbo.Customer (CustomerID, PersonID, TerritoryID) VALUES (50, 1050, 2);
SET IDENTITY_INSERT dbo.Customer OFF;
GO

-- Populate SalesPerson
SET IDENTITY_INSERT dbo.SalesPerson ON;
INSERT INTO dbo.SalesPerson (SalesPersonID, TerritoryID, SalesYTD) VALUES (1, 1, 2500000.00);
INSERT INTO dbo.SalesPerson (SalesPersonID, TerritoryID, SalesYTD) VALUES (2, 1, 2500000.00);
INSERT INTO dbo.SalesPerson (SalesPersonID, TerritoryID, SalesYTD) VALUES (3, 1, 1850000.00);
INSERT INTO dbo.SalesPerson (SalesPersonID, TerritoryID, SalesYTD) VALUES (4, 1, 920000.00);
INSERT INTO dbo.SalesPerson (SalesPersonID, TerritoryID, SalesYTD) VALUES (5, 2, 3100000.00);
INSERT INTO dbo.SalesPerson (SalesPersonID, TerritoryID, SalesYTD) VALUES (6, 2, 1600000.00);
INSERT INTO dbo.SalesPerson (SalesPersonID, TerritoryID, SalesYTD) VALUES (7, 2, 1600000.00);
INSERT INTO dbo.SalesPerson (SalesPersonID, TerritoryID, SalesYTD) VALUES (8, 2, 740000.00);
INSERT INTO dbo.SalesPerson (SalesPersonID, TerritoryID, SalesYTD) VALUES (9, 3, 2200000.00);
INSERT INTO dbo.SalesPerson (SalesPersonID, TerritoryID, SalesYTD) VALUES (10, 3, 1450000.00);
INSERT INTO dbo.SalesPerson (SalesPersonID, TerritoryID, SalesYTD) VALUES (11, 3, 1100000.00);
INSERT INTO dbo.SalesPerson (SalesPersonID, TerritoryID, SalesYTD) VALUES (12, 3, 680000.00);
INSERT INTO dbo.SalesPerson (SalesPersonID, TerritoryID, SalesYTD) VALUES (13, 4, 1950000.00);
INSERT INTO dbo.SalesPerson (SalesPersonID, TerritoryID, SalesYTD) VALUES (14, 4, 1950000.00);
INSERT INTO dbo.SalesPerson (SalesPersonID, TerritoryID, SalesYTD) VALUES (15, 4, 1200000.00);
INSERT INTO dbo.SalesPerson (SalesPersonID, TerritoryID, SalesYTD) VALUES (16, 4, 510000.00);
SET IDENTITY_INSERT dbo.SalesPerson OFF;
GO

-- Populate SalesOrder
SET IDENTITY_INSERT dbo.SalesOrder ON;
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43659, '2022-04-22', 1, 5, 1, 139184.53);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43660, '2022-04-16', 1, 10, 1, 16874.95);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43661, '2023-02-11', 1, 5, 1, 56197.05);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43662, '2023-07-23', 1, 16, 1, 6884.97);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43663, '2024-12-10', 1, 13, 1, 148907.85);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43664, '2022-04-19', 2, 14, 2, 162951.67);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43665, '2022-09-02', 2, 11, 2, 605.19);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43666, '2023-10-27', 2, 14, 2, 42913.26);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43667, '2023-08-05', 2, 16, 2, 3574.03);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43668, '2024-08-31', 2, 9, 2, 137443.09);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43669, '2022-03-03', 3, 2, 3, 93223.29);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43670, '2022-12-16', 3, 3, 3, 925.30);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43671, '2023-11-25', 3, 1, 3, 201894.95);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43672, '2023-06-16', 3, NULL, 3, 10205.93);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43673, '2024-07-20', 3, 14, 3, 89456.75);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43674, '2022-11-01', 4, 14, 4, 70857.15);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43675, '2022-11-05', 4, NULL, 4, 971.68);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43676, '2023-07-19', 4, 1, 4, 45926.73);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43677, '2023-03-24', 4, 6, 4, 19072.56);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43678, '2024-01-22', 4, 5, 4, 123155.90);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43679, '2022-05-12', 5, 13, 1, 45297.33);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43680, '2022-02-07', 5, 3, 1, 21361.07);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43681, '2023-11-23', 5, 2, 1, 36650.25);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43682, '2023-07-28', 5, 12, 1, 5033.89);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43683, '2024-08-24', 5, 5, 1, 194042.25);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43684, '2022-01-26', 6, 5, 2, 110413.06);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43685, '2022-09-07', 6, 10, 2, 4886.70);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43686, '2023-12-04', 6, 14, 2, 117917.87);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43687, '2023-04-22', 6, NULL, 2, 4268.57);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43688, '2024-02-23', 6, 14, 2, 41536.95);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43689, '2022-01-05', 7, 1, 3, 103769.83);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43690, '2022-01-22', 7, 6, 3, 27099.92);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43691, '2023-06-27', 7, 5, 3, 131457.36);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43692, '2023-09-27', 7, 3, 3, 4871.86);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43693, '2024-09-07', 7, 13, 3, 183239.20);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43694, '2022-08-01', 8, 9, 4, 124378.10);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43695, '2022-12-27', 8, NULL, 4, 7559.97);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43696, '2023-11-17', 8, 14, 4, 174286.93);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43697, '2023-06-02', 8, 12, 4, 2083.46);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43698, '2024-01-13', 8, 9, 4, 173759.40);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43699, '2022-12-10', 9, 9, 1, 130681.95);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43700, '2022-11-08', 9, 7, 1, 13656.33);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43701, '2023-02-13', 9, 5, 1, 167289.41);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43702, '2023-08-02', 9, NULL, 1, 11920.35);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43703, '2024-11-16', 9, 9, 1, 139660.66);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43704, '2022-03-11', 10, 5, 2, 132128.62);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43705, '2022-04-13', 10, 7, 2, 209.94);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43706, '2023-01-17', 10, 13, 2, 116496.30);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43707, '2023-09-11', 10, 16, 2, 24056.85);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43708, '2024-10-29', 10, 13, 2, 183183.29);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43709, '2022-08-04', 11, 2, 3, 2000.50);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43710, '2022-06-04', 11, 6, 3, 15878.95);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43711, '2023-06-04', 11, 1, 3, 181876.15);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43712, '2023-06-25', 11, 12, 3, 8187.00);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43713, '2022-09-20', 12, 13, 4, 97.80);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43714, '2022-05-06', 12, NULL, 4, 11920.35);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43715, '2023-11-03', 12, 5, 4, 162983.47);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43716, '2023-07-06', 12, NULL, 4, 21638.82);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43717, '2022-01-29', 13, 1, 1, 14660.10);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43718, '2022-02-11', 13, 11, 1, 15386.43);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43719, '2023-09-26', 13, 13, 1, 97.80);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43720, '2023-06-17', 13, 3, 1, 13890.26);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43721, '2022-11-19', 14, 5, 2, 2151.42);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43722, '2022-07-08', 14, 6, 2, 3853.57);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43723, '2023-01-04', 14, 5, 2, 13845.89);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43724, '2023-09-24', 14, 7, 2, 353.39);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43725, '2022-05-20', 15, 2, 3, 1000.00);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43726, '2022-04-22', 15, 4, 3, 840.00);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43727, '2023-04-10', 15, 2, 3, 1619.96);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43728, '2023-05-07', 15, NULL, 3, 2851.45);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43729, '2022-05-12', 16, 5, 4, 539.94);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43730, '2022-08-02', 16, NULL, 4, 14416.34);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43731, '2023-01-24', 16, 14, 4, 20803.27);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43732, '2023-09-24', 16, 16, 4, 9851.46);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43733, '2022-09-25', 17, 13, 1, 703.95);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43734, '2022-05-25', 17, 7, 1, 8755.87);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43735, '2023-07-30', 17, 1, 1, 599.92);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43736, '2023-09-01', 17, 7, 1, 4294.50);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43737, '2022-04-11', 18, 1, 2, 10385.23);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43738, '2022-07-03', 18, 6, 2, 12770.87);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43739, '2023-11-20', 18, 14, 2, 317.92);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43740, '2023-04-25', 18, NULL, 2, 625.00);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43741, '2023-06-30', 19, 14, 3, 100299.64);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43742, '2024-12-10', 19, 15, 3, 39570.50);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43743, '2024-02-25', 19, 6, 3, 16747.90);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43744, '2023-03-19', 20, 1, 4, 21869.85);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43745, '2024-12-09', 20, 14, 4, 175782.59);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43746, '2024-08-14', 20, 16, 4, 5726.00);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43747, '2023-07-31', 21, 2, 1, 128965.19);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43748, '2024-04-07', 21, NULL, 1, 74249.78);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43749, '2024-03-12', 21, 11, 1, 19072.56);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43750, '2023-01-27', 22, 1, 2, 273051.79);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43751, '2024-08-25', 22, 15, 2, 124621.74);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43752, '2024-08-22', 22, 11, 2, 5963.90);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43753, '2023-11-24', 23, 9, 3, 84837.39);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43754, '2024-06-07', 23, 2, 3, 196888.37);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43755, '2024-04-18', 23, 6, 3, 9154.84);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43756, '2023-05-25', 24, 1, 4, 187562.84);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43757, '2024-10-07', 24, NULL, 4, 53674.05);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43758, '2024-07-17', 24, 4, 4, 16731.92);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43759, '2023-05-28', 25, 1, 1, 118281.87);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43760, '2024-01-03', 25, 13, 1, 34.99);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43761, '2024-09-28', 25, 6, 1, 2360.54);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43762, '2023-12-10', 26, 14, 2, 3779.93);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43763, '2024-06-07', 26, 13, 2, 242.92);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43764, '2024-12-19', 26, 3, 2, 7157.50);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43765, '2023-11-28', 27, 13, 3, 14417.41);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43766, '2024-12-05', 27, NULL, 3, 1784.49);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43767, '2024-04-22', 27, 11, 3, 2311.10);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43768, '2023-09-22', 28, 2, 4, 14679.90);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43769, '2024-05-31', 28, 15, 4, 8594.94);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43770, '2024-11-26', 28, 11, 4, 17408.49);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43771, '2023-09-21', 29, 13, 1, 596.94);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43772, '2024-03-23', 29, 1, 1, 12309.93);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43773, '2024-04-02', 29, 7, 1, 11452.00);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43774, '2023-04-23', 30, 5, 2, 20765.42);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43775, '2024-05-21', 30, NULL, 2, 37938.01);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43776, '2024-03-09', 30, 3, 2, 421.40);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43777, '2023-07-07', 31, 13, 3, 25085.89);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43778, '2024-07-27', 31, 9, 3, 512.98);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43779, '2024-01-06', 31, 8, 3, 7272.45);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43780, '2023-05-06', 32, 5, 4, 6388.06);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43781, '2024-12-17', 32, 14, 4, 12404.83);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43782, '2024-07-20', 32, 7, 4, 4026.22);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43783, '2023-02-25', 33, 5, 1, 2983.29);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43784, '2024-07-26', 33, NULL, 1, 10984.85);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43785, '2024-07-02', 33, 11, 1, 1456.36);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43786, '2022-06-07', 34, NULL, 2, 30293.30);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43787, '2022-04-29', 34, 9, 2, 12013.85);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43788, '2022-09-26', 35, 10, 3, 4147.40);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43789, '2022-02-07', 35, 1, 3, 30703.67);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43790, '2022-02-16', 36, NULL, 4, 947.98);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43791, '2022-12-03', 36, 13, 4, 7074.88);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43792, '2022-04-06', 37, 6, 1, 850.22);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43793, '2022-09-22', 37, 5, 1, 1020.33);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43794, '2022-12-20', 38, NULL, 2, 3828.27);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43795, '2022-07-09', 38, 9, 2, 2443.35);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43796, '2022-06-21', 39, 16, 3, 720.00);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43797, '2022-11-28', 39, 2, 3, 12791.93);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43798, '2022-10-14', 40, NULL, 4, 6826.26);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43799, '2022-08-09', 40, 5, 4, 244.93);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43800, '2022-03-11', 41, 8, 1, 2788.63);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43801, '2022-01-12', 41, 1, 1, 244.93);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43802, '2022-09-25', 42, NULL, 2, 5223.57);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43803, '2022-08-11', 42, 13, 2, 20944.85);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43804, '2022-03-13', 43, 11, 3, 18443.28);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43805, '2022-01-20', 43, 14, 3, 3425.95);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43806, '2024-09-10', 5, 1, 1, 60319.74);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43807, '2023-11-19', 4, 1, 4, 168844.26);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43808, '2024-04-28', 13, 1, 1, 96284.65);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43809, '2024-08-24', 17, 1, 1, 64124.81);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43810, '2022-06-27', 3, 1, 3, 134758.41);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43811, '2023-02-18', 16, 1, 4, 135579.24);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43812, '2022-08-04', 9, 2, 1, 187941.30);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43813, '2022-03-01', 7, 2, 3, 163497.51);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43814, '2024-02-22', 14, 2, 2, 132797.45);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43815, '2024-07-30', 15, 2, 3, 42524.75);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43816, '2022-01-19', 12, 2, 4, 198039.78);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43817, '2022-08-04', 3, 2, 3, 101472.76);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43818, '2022-05-29', 18, 5, 2, 141523.09);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43819, '2022-11-12', 17, 5, 1, 36650.25);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43820, '2023-11-03', 5, 5, 1, 171676.19);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43821, '2022-03-25', 18, 5, 2, 178106.83);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43822, '2022-06-17', 11, 5, 3, 133660.16);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43823, '2023-09-20', 14, 5, 2, 26243.82);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43824, '2022-01-18', 2, 9, 2, 159335.31);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43825, '2024-05-07', 10, 9, 2, 47681.40);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43826, '2023-11-03', 16, 9, 4, 126627.53);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43827, '2022-12-22', 10, 9, 2, 50102.50);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43828, '2024-03-12', 14, 9, 2, 95360.24);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43829, '2024-07-20', 10, 9, 2, 213696.17);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43830, '2024-06-11', 18, 13, 2, 152030.34);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43831, '2024-03-19', 6, 13, 2, 136764.51);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43832, '2022-09-04', 16, 13, 4, 149576.87);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43833, '2023-10-15', 6, 13, 2, 172344.20);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43834, '2024-10-26', 10, 13, 2, 27701.81);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43835, '2023-01-20', 10, 13, 2, 104703.75);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43836, '2024-11-10', 7, 14, 3, 184440.62);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43837, '2024-08-30', 6, 14, 2, 115940.94);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43838, '2022-03-13', 16, 14, 4, 75291.00);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43839, '2024-09-02', 7, 14, 3, 184171.92);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43840, '2023-05-15', 9, 14, 1, 34356.00);
INSERT INTO dbo.SalesOrder (SalesOrderID, OrderDate, CustomerID, SalesPersonID, TerritoryID, TotalDue) VALUES (43841, '2022-03-11', 1, 14, 1, 60319.74);
SET IDENTITY_INSERT dbo.SalesOrder OFF;
GO

-- Populate SalesOrderDetail
SET IDENTITY_INSERT dbo.SalesOrderDetail ON;
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43659, 1, 10, 18, 2294.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43659, 2, 4, 29, 3374.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43660, 3, 4, 5, 3374.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43661, 4, 6, 23, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43662, 5, 10, 3, 2294.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43663, 6, 13, 20, 1214.85);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43663, 7, 5, 23, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43663, 8, 5, 28, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43664, 9, 2, 15, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43664, 10, 6, 31, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43664, 11, 12, 23, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43665, 12, 18, 1, 539.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43665, 13, 52, 2, 32.60);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43666, 14, 8, 18, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43667, 15, 41, 5, 49.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43667, 16, 23, 5, 594.83);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43667, 17, 42, 7, 49.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43668, 18, 6, 15, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43668, 19, 3, 16, 3399.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43668, 20, 21, 34, 1364.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43669, 21, 10, 21, 2294.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43669, 22, 21, 33, 1364.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43670, 23, 47, 2, 159.00);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43670, 24, 29, 5, 121.46);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43671, 25, 21, 31, 1364.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43671, 26, 1, 35, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43671, 27, 20, 24, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43672, 28, 12, 7, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43673, 29, 2, 25, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43674, 30, 6, 29, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43675, 31, 29, 8, 121.46);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43676, 32, 11, 27, 1700.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43677, 33, 8, 8, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43678, 34, 6, 34, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43678, 35, 19, 28, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43679, 36, 8, 19, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43680, 37, 7, 7, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43680, 38, 52, 1, 32.60);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43680, 39, 9, 2, 2319.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43681, 40, 5, 15, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43682, 41, 18, 5, 539.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43682, 42, 28, 6, 256.49);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43682, 43, 47, 5, 159.00);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43683, 44, 3, 22, 3399.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43683, 45, 7, 23, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43683, 46, 2, 18, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43684, 47, 8, 18, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43684, 48, 4, 20, 3374.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43685, 49, 6, 2, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43686, 50, 12, 18, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43686, 51, 5, 23, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43686, 52, 21, 26, 1364.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43687, 53, 24, 4, 404.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43687, 54, 25, 7, 364.09);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43687, 55, 41, 2, 49.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43688, 56, 6, 17, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43689, 57, 1, 29, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43690, 58, 3, 4, 3399.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43690, 59, 4, 4, 3374.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43691, 60, 9, 32, 2319.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43691, 61, 7, 24, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43692, 62, 43, 6, 24.49);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43692, 63, 16, 6, 769.49);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43692, 64, 40, 2, 53.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43693, 65, 2, 35, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43693, 66, 9, 25, 2319.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43694, 67, 21, 23, 1364.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43694, 68, 7, 30, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43694, 69, 20, 15, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43695, 70, 9, 3, 2319.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43695, 71, 49, 5, 120.00);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43696, 72, 20, 20, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43696, 73, 6, 29, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43696, 74, 3, 22, 3399.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43697, 75, 16, 2, 769.49);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43697, 76, 37, 7, 63.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43697, 77, 42, 2, 49.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43698, 78, 3, 32, 3399.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43698, 79, 9, 28, 2319.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43699, 80, 7, 35, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43699, 81, 20, 33, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43700, 82, 50, 1, 34.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43700, 83, 8, 5, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43700, 84, 11, 1, 1700.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43701, 85, 2, 32, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43701, 86, 10, 23, 2294.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43702, 87, 8, 5, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43703, 88, 7, 23, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43703, 89, 20, 20, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43703, 90, 6, 23, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43704, 91, 6, 16, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43704, 92, 2, 26, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43705, 93, 51, 6, 34.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43706, 94, 11, 18, 1700.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43706, 95, 2, 24, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43707, 96, 4, 7, 3374.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43707, 97, 40, 8, 53.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43708, 98, 3, 19, 3399.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43708, 99, 4, 18, 3374.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43708, 100, 11, 34, 1700.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43709, 101, 21, 1, 1364.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43709, 102, 47, 4, 159.00);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43710, 103, 12, 5, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43710, 104, 20, 6, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43711, 105, 21, 23, 1364.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43711, 106, 3, 35, 3399.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43711, 107, 20, 22, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43712, 108, 21, 6, 1364.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43713, 109, 52, 3, 32.60);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43714, 110, 8, 5, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43715, 111, 12, 21, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43715, 112, 1, 23, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43715, 113, 7, 21, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43716, 114, 5, 4, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43716, 115, 13, 7, 1214.85);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43716, 116, 14, 3, 1120.49);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43717, 117, 5, 6, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43718, 118, 50, 1, 34.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43718, 119, 19, 1, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43718, 120, 9, 6, 2319.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43719, 121, 52, 3, 32.60);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43720, 122, 51, 5, 34.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43720, 123, 23, 7, 594.83);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43720, 124, 21, 7, 1364.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43721, 125, 19, 1, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43721, 126, 35, 8, 89.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43722, 127, 19, 1, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43722, 128, 45, 4, 9.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43722, 129, 7, 1, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43723, 130, 11, 8, 1700.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43723, 131, 45, 8, 9.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43723, 132, 40, 3, 53.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43724, 133, 43, 3, 24.49);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43724, 134, 50, 8, 34.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43725, 135, 48, 8, 125.00);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43726, 136, 49, 7, 120.00);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43727, 137, 24, 4, 404.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43728, 138, 21, 2, 1364.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43728, 139, 44, 5, 24.49);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43729, 140, 35, 6, 89.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43730, 141, 47, 5, 159.00);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43730, 142, 8, 5, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43730, 143, 11, 1, 1700.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43731, 144, 10, 8, 2294.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43731, 145, 6, 1, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43732, 146, 21, 7, 1364.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43732, 147, 36, 4, 74.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43733, 148, 35, 5, 89.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43733, 149, 38, 4, 63.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43734, 150, 50, 7, 34.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43734, 151, 21, 6, 1364.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43734, 152, 39, 6, 53.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43735, 153, 36, 8, 74.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43736, 154, 20, 3, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43737, 155, 29, 6, 121.46);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43737, 156, 21, 7, 1364.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43737, 157, 51, 3, 34.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43738, 158, 40, 4, 53.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43738, 159, 4, 3, 3374.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43738, 160, 24, 6, 404.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43739, 161, 39, 2, 53.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43739, 162, 50, 4, 34.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43739, 163, 50, 2, 34.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43740, 164, 48, 5, 125.00);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43741, 165, 3, 16, 3399.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43741, 166, 10, 20, 2294.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43742, 167, 21, 29, 1364.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43743, 168, 50, 2, 34.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43743, 169, 3, 4, 3399.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43743, 170, 16, 4, 769.49);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43744, 171, 12, 15, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43745, 172, 7, 29, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43745, 173, 13, 35, 1214.85);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43745, 174, 4, 19, 3374.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43746, 175, 19, 4, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43747, 176, 5, 21, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43747, 177, 10, 16, 2294.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43747, 178, 21, 30, 1364.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43748, 179, 4, 22, 3374.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43749, 180, 7, 8, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43750, 181, 2, 35, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43750, 182, 8, 30, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43750, 183, 7, 32, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43751, 184, 10, 20, 2294.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43751, 185, 2, 22, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43752, 186, 34, 5, 89.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43752, 187, 37, 5, 63.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43752, 188, 17, 7, 742.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43753, 189, 7, 27, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43753, 190, 21, 15, 1364.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43754, 191, 4, 28, 3374.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43754, 192, 13, 34, 1214.85);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43754, 193, 5, 25, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43755, 194, 40, 3, 53.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43755, 195, 50, 7, 34.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43755, 196, 12, 6, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43756, 197, 5, 34, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43756, 198, 2, 22, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43756, 199, 19, 18, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43757, 200, 1, 15, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43758, 201, 3, 4, 3399.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43758, 202, 15, 4, 782.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43759, 203, 3, 28, 3399.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43759, 204, 13, 19, 1214.85);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43760, 205, 50, 1, 34.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43761, 206, 26, 7, 337.22);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43762, 207, 18, 7, 539.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43763, 208, 29, 2, 121.46);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43764, 209, 20, 5, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43765, 210, 43, 1, 24.49);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43765, 211, 12, 8, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43765, 212, 21, 2, 1364.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43766, 213, 23, 3, 594.83);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43767, 214, 26, 5, 337.22);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43767, 215, 48, 5, 125.00);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43768, 216, 3, 2, 3399.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43768, 217, 9, 2, 2319.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43768, 218, 18, 6, 539.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43769, 219, 11, 5, 1700.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43769, 220, 34, 1, 89.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43770, 221, 8, 7, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43770, 222, 49, 6, 120.00);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43771, 223, 45, 6, 9.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43771, 224, 34, 6, 89.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43772, 225, 52, 5, 32.60);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43772, 226, 11, 7, 1700.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43772, 227, 49, 2, 120.00);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43773, 228, 20, 8, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43774, 229, 11, 8, 1700.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43774, 230, 20, 5, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43775, 231, 1, 4, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43775, 232, 4, 7, 3374.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43776, 233, 42, 6, 49.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43776, 234, 29, 1, 121.46);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43777, 235, 2, 2, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43777, 236, 45, 4, 9.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43777, 237, 2, 5, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43778, 238, 28, 2, 256.49);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43779, 239, 34, 5, 89.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43779, 240, 21, 5, 1364.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43780, 241, 43, 7, 24.49);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43780, 242, 23, 8, 594.83);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43780, 243, 12, 1, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43781, 244, 12, 2, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43781, 245, 14, 8, 1120.49);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43781, 246, 36, 7, 74.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43782, 247, 38, 8, 63.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43782, 248, 25, 6, 364.09);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43782, 249, 27, 4, 333.42);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43783, 250, 6, 1, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43783, 251, 34, 6, 89.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43784, 252, 24, 5, 404.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43784, 253, 18, 8, 539.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43784, 254, 9, 2, 2319.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43785, 255, 25, 4, 364.09);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43786, 256, 3, 7, 3399.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43786, 257, 15, 6, 782.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43786, 258, 28, 7, 256.49);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43787, 259, 41, 7, 49.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43787, 260, 12, 8, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43788, 261, 51, 5, 34.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43788, 262, 48, 1, 125.00);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43788, 263, 16, 5, 769.49);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43789, 264, 6, 5, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43789, 265, 10, 8, 2294.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43789, 266, 38, 2, 63.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43790, 267, 40, 2, 53.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43790, 268, 49, 7, 120.00);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43791, 269, 19, 3, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43791, 270, 19, 1, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43791, 271, 26, 4, 337.22);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43792, 272, 29, 7, 121.46);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43793, 273, 38, 7, 63.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43793, 274, 35, 1, 89.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43793, 275, 29, 4, 121.46);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43794, 276, 48, 2, 125.00);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43794, 277, 2, 1, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43795, 278, 5, 1, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43796, 279, 49, 6, 120.00);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43797, 280, 12, 4, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43797, 281, 9, 3, 2319.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43798, 282, 16, 8, 769.49);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43798, 283, 52, 4, 32.60);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43798, 284, 34, 6, 89.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43799, 285, 50, 7, 34.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43800, 286, 25, 7, 364.09);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43800, 287, 49, 2, 120.00);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43801, 288, 50, 7, 34.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43802, 289, 17, 6, 742.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43802, 290, 28, 3, 256.49);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43803, 291, 38, 3, 63.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43803, 292, 19, 2, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43803, 293, 2, 5, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43804, 294, 47, 2, 159.00);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43804, 295, 8, 4, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43804, 296, 20, 6, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43805, 297, 49, 3, 120.00);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43805, 298, 12, 2, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43805, 299, 42, 3, 49.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43806, 300, 9, 26, 2319.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43807, 301, 10, 19, 2294.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43807, 302, 2, 19, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43807, 303, 1, 16, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43808, 304, 20, 17, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43808, 305, 5, 20, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43808, 306, 13, 19, 1214.85);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43809, 307, 4, 19, 3374.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43810, 308, 8, 16, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43810, 309, 2, 27, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43811, 310, 12, 30, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43811, 311, 6, 21, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43811, 312, 8, 17, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43812, 313, 1, 28, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43812, 314, 4, 26, 3374.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43813, 315, 12, 33, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43813, 316, 8, 32, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43813, 317, 5, 16, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43814, 318, 4, 18, 3374.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43814, 319, 12, 16, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43814, 320, 9, 21, 2319.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43815, 321, 11, 25, 1700.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43816, 322, 2, 18, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43816, 323, 12, 33, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43816, 324, 6, 35, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43817, 325, 10, 24, 2294.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43817, 326, 21, 34, 1364.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43818, 327, 12, 23, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43818, 328, 19, 33, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43818, 329, 4, 18, 3374.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43819, 330, 6, 15, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43820, 331, 1, 31, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43820, 332, 4, 18, 3374.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43821, 333, 10, 28, 2294.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43821, 334, 1, 20, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43821, 335, 12, 29, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43822, 336, 3, 24, 3399.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43822, 337, 13, 24, 1214.85);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43822, 338, 20, 16, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43823, 339, 12, 18, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43824, 340, 11, 20, 1700.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43824, 341, 12, 34, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43824, 342, 5, 31, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43825, 343, 8, 20, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43826, 344, 2, 19, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43826, 345, 6, 24, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43827, 346, 20, 35, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43828, 347, 10, 16, 2294.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43828, 348, 5, 24, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43829, 349, 2, 31, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43829, 350, 6, 28, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43829, 351, 19, 24, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43830, 352, 5, 33, 2443.35);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43830, 353, 3, 21, 3399.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43831, 354, 10, 27, 2294.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43831, 355, 3, 22, 3399.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43832, 356, 2, 31, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43832, 357, 20, 27, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43833, 358, 10, 35, 2294.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43833, 359, 9, 25, 2319.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43833, 360, 11, 20, 1700.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43834, 361, 12, 19, 1457.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43835, 362, 11, 30, 1700.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43835, 363, 1, 15, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43836, 364, 2, 17, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43836, 365, 1, 23, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43836, 366, 10, 18, 2294.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43837, 367, 2, 22, 3578.27);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43837, 368, 20, 26, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43838, 369, 21, 30, 1364.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43838, 370, 20, 24, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43839, 371, 3, 20, 3399.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43839, 372, 8, 19, 2384.07);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43839, 373, 4, 21, 3374.99);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43840, 374, 19, 24, 1431.50);
INSERT INTO dbo.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice) VALUES (43841, 375, 9, 26, 2319.99);
SET IDENTITY_INSERT dbo.SalesOrderDetail OFF;
GO

PRINT 'Database PBDModul5 berhasil dibuat dan diisi data sampel Modul V.';
GO
