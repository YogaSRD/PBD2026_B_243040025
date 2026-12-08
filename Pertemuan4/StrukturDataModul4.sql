---------------------------------------------------------------------
-- Script Database Praktikum Pemrograman Basis Data
-- Mendukung Modul III (Single Dataset) & Modul IV (Multi Dataset)
--
-- Database : PBDModul4
-- Schemas  : HumanResources, Production, Sales
-- Tables   : HumanResources.Department, HumanResources.Shift,
--            HumanResources.Employee, HumanResources.EmployeeDemo,
--            Production.ProductCategory, Production.ProductSubcategory,
--            Production.Product, Sales.SalesTerritory, Sales.Customer,
--            Sales.SalesOrderHeader, Sales.SpecialOfferProduct,
--            Sales.SalesOrderDetail
-- Supported: SQL Server 2016+ (SSMS / DataGrip / Docker SQL Server)
---------------------------------------------------------------------

USE master;
GO

IF DB_ID(N'PBDModul4') IS NOT NULL
BEGIN
    ALTER DATABASE PBDModul4 SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE PBDModul4;
END
GO

CREATE DATABASE PBDModul4;
GO

USE PBDModul4;
GO

---------------------------------------------------------------------
-- Create Schemas
---------------------------------------------------------------------
CREATE SCHEMA HumanResources AUTHORIZATION dbo;
GO
CREATE SCHEMA Production AUTHORIZATION dbo;
GO
CREATE SCHEMA Sales AUTHORIZATION dbo;
GO

---------------------------------------------------------------------
-- Create Tables
---------------------------------------------------------------------

-- 1. HumanResources.Department
CREATE TABLE HumanResources.Department
(
    DepartmentID SMALLINT     NOT NULL IDENTITY(1, 1),
    Name         NVARCHAR(50) NOT NULL,
    GroupName    NVARCHAR(50) NOT NULL,
    ModifiedDate DATETIME     NOT NULL CONSTRAINT DF_Department_ModifiedDate DEFAULT (GETDATE()),
    CONSTRAINT PK_Department_DepartmentID PRIMARY KEY CLUSTERED (DepartmentID),
    CONSTRAINT AK_Department_Name UNIQUE NONCLUSTERED (Name)
);

-- 2. HumanResources.Shift
CREATE TABLE HumanResources.Shift
(
    ShiftID      TINYINT      NOT NULL IDENTITY(1, 1),
    Name         NVARCHAR(50) NOT NULL,
    StartTime    TIME(7)      NOT NULL,
    EndTime      TIME(7)      NOT NULL,
    ModifiedDate DATETIME     NOT NULL CONSTRAINT DF_Shift_ModifiedDate DEFAULT (GETDATE()),
    CONSTRAINT PK_Shift_ShiftID PRIMARY KEY CLUSTERED (ShiftID),
    CONSTRAINT AK_Shift_Name UNIQUE NONCLUSTERED (Name)
);

-- 3. HumanResources.Employee
CREATE TABLE HumanResources.Employee
(
    BusinessEntityID INT           NOT NULL IDENTITY(1, 1),
    NationalIDNumber NVARCHAR(15)  NOT NULL,
    LoginID          NVARCHAR(256) NOT NULL,
    JobTitle         NVARCHAR(50)  NOT NULL,
    BirthDate        DATE          NOT NULL,
    MaritalStatus    NCHAR(1)      NOT NULL,
    Gender           NCHAR(1)      NOT NULL,
    HireDate         DATE          NOT NULL,
    SalariedFlag     BIT           NOT NULL CONSTRAINT DF_Employee_SalariedFlag DEFAULT (1),
    ModifiedDate     DATETIME      NOT NULL CONSTRAINT DF_Employee_ModifiedDate DEFAULT (GETDATE()),
    CONSTRAINT PK_Employee_BusinessEntityID PRIMARY KEY CLUSTERED (BusinessEntityID),
    CONSTRAINT AK_Employee_NationalIDNumber UNIQUE NONCLUSTERED (NationalIDNumber),
    CONSTRAINT AK_Employee_LoginID UNIQUE NONCLUSTERED (LoginID),
    CONSTRAINT CK_Employee_MaritalStatus CHECK (UPPER(MaritalStatus) IN ('M', 'S')),
    CONSTRAINT CK_Employee_Gender CHECK (UPPER(Gender) IN ('M', 'F'))
);

-- 4. HumanResources.EmployeeDemo (untuk Latihan 5 Self Join)
CREATE TABLE HumanResources.EmployeeDemo
(
    BusinessEntityID INT           NOT NULL,
    EmployeeID       INT           NOT NULL,
    ManagerID        INT           NULL,
    FullName         NVARCHAR(100) NOT NULL,
    JobTitle         NVARCHAR(50)  NOT NULL,
    CONSTRAINT PK_EmployeeDemo_BusinessEntityID PRIMARY KEY CLUSTERED (BusinessEntityID),
    CONSTRAINT AK_EmployeeDemo_EmployeeID UNIQUE NONCLUSTERED (EmployeeID),
    CONSTRAINT FK_EmployeeDemo_Manager FOREIGN KEY (ManagerID) REFERENCES HumanResources.EmployeeDemo(EmployeeID)
);

-- 5. Production.ProductCategory
CREATE TABLE Production.ProductCategory
(
    ProductCategoryID INT          NOT NULL IDENTITY(1, 1),
    Name              NVARCHAR(50) NOT NULL,
    ModifiedDate      DATETIME     NOT NULL CONSTRAINT DF_ProductCategory_ModifiedDate DEFAULT (GETDATE()),
    CONSTRAINT PK_ProductCategory_ProductCategoryID PRIMARY KEY CLUSTERED (ProductCategoryID),
    CONSTRAINT AK_ProductCategory_Name UNIQUE NONCLUSTERED (Name)
);

-- 6. Production.ProductSubcategory
CREATE TABLE Production.ProductSubcategory
(
    ProductSubcategoryID INT          NOT NULL IDENTITY(1, 1),
    ProductCategoryID    INT          NOT NULL,
    Name                 NVARCHAR(50) NOT NULL,
    ModifiedDate         DATETIME     NOT NULL CONSTRAINT DF_ProductSubcategory_ModifiedDate DEFAULT (GETDATE()),
    CONSTRAINT PK_ProductSubcategory_ProductSubcategoryID PRIMARY KEY CLUSTERED (ProductSubcategoryID),
    CONSTRAINT AK_ProductSubcategory_Name UNIQUE NONCLUSTERED (Name),
    CONSTRAINT FK_ProductSubcategory_ProductCategory FOREIGN KEY (ProductCategoryID) REFERENCES Production.ProductCategory(ProductCategoryID)
);

-- 7. Production.Product
CREATE TABLE Production.Product
(
    ProductID            INT           NOT NULL IDENTITY(1, 1),
    Name                 NVARCHAR(50)  NOT NULL,
    ProductNumber        NVARCHAR(25)  NOT NULL,
    Color                NVARCHAR(15)  NULL,
    StandardCost         MONEY         NOT NULL CONSTRAINT DF_Product_StandardCost DEFAULT (0.00),
    ListPrice            MONEY         NOT NULL CONSTRAINT DF_Product_ListPrice DEFAULT (0.00),
    Size                 NVARCHAR(5)   NULL,
    ProductSubcategoryID INT           NULL,
    SafetyStockLevel     SMALLINT      NOT NULL CONSTRAINT DF_Product_SafetyStockLevel DEFAULT (500),
    ReorderPoint         SMALLINT      NOT NULL CONSTRAINT DF_Product_ReorderPoint DEFAULT (375),
    DaysToManufacture    INT           NOT NULL CONSTRAINT DF_Product_DaysToManufacture DEFAULT (0),
    SellStartDate        DATETIME      NOT NULL CONSTRAINT DF_Product_SellStartDate DEFAULT (GETDATE()),
    ModifiedDate         DATETIME      NOT NULL CONSTRAINT DF_Product_ModifiedDate DEFAULT (GETDATE()),
    CONSTRAINT PK_Product_ProductID PRIMARY KEY CLUSTERED (ProductID),
    CONSTRAINT AK_Product_ProductNumber UNIQUE NONCLUSTERED (ProductNumber),
    CONSTRAINT FK_Product_ProductSubcategory FOREIGN KEY (ProductSubcategoryID) REFERENCES Production.ProductSubcategory(ProductSubcategoryID),
    CONSTRAINT CK_Product_StandardCost CHECK (StandardCost >= 0.00),
    CONSTRAINT CK_Product_ListPrice CHECK (ListPrice >= 0.00)
);

CREATE NONCLUSTERED INDEX IX_Product_Name ON Production.Product(Name);
CREATE NONCLUSTERED INDEX IX_Product_Color ON Production.Product(Color);
CREATE NONCLUSTERED INDEX IX_Product_SubcategoryID ON Production.Product(ProductSubcategoryID);

-- 8. Sales.SalesTerritory
CREATE TABLE Sales.SalesTerritory
(
    TerritoryID       INT          NOT NULL IDENTITY(1, 1),
    Name              NVARCHAR(50) NOT NULL,
    CountryRegionCode NVARCHAR(3)  NOT NULL,
    [Group]           NVARCHAR(50) NOT NULL,
    ModifiedDate      DATETIME     NOT NULL CONSTRAINT DF_SalesTerritory_ModifiedDate DEFAULT (GETDATE()),
    CONSTRAINT PK_SalesTerritory_TerritoryID PRIMARY KEY CLUSTERED (TerritoryID),
    CONSTRAINT AK_SalesTerritory_Name UNIQUE NONCLUSTERED (Name)
);

-- 9. Sales.Customer
CREATE TABLE Sales.Customer
(
    CustomerID    INT          NOT NULL IDENTITY(1, 1),
    AccountNumber NVARCHAR(20) NOT NULL,
    TerritoryID   INT          NULL,
    ModifiedDate  DATETIME     NOT NULL CONSTRAINT DF_Customer_ModifiedDate DEFAULT (GETDATE()),
    CONSTRAINT PK_Customer_CustomerID PRIMARY KEY CLUSTERED (CustomerID),
    CONSTRAINT AK_Customer_AccountNumber UNIQUE NONCLUSTERED (AccountNumber),
    CONSTRAINT FK_Customer_SalesTerritory FOREIGN KEY (TerritoryID) REFERENCES Sales.SalesTerritory(TerritoryID)
);

-- 10. Sales.SalesOrderHeader
CREATE TABLE Sales.SalesOrderHeader
(
    SalesOrderID INT      NOT NULL IDENTITY(43659, 1),
    OrderDate    DATETIME NOT NULL,
    ShipDate     DATETIME NULL,
    CustomerID   INT      NOT NULL,
    TerritoryID  INT      NULL,
    SubTotal     MONEY    NOT NULL CONSTRAINT DF_SalesOrderHeader_SubTotal DEFAULT (0.00),
    TaxAmt       MONEY    NOT NULL CONSTRAINT DF_SalesOrderHeader_TaxAmt DEFAULT (0.00),
    Freight      MONEY    NOT NULL CONSTRAINT DF_SalesOrderHeader_Freight DEFAULT (0.00),
    TotalDue     MONEY    NOT NULL,
    OrderYear    AS (YEAR(OrderDate)),
    ModifiedDate DATETIME NOT NULL CONSTRAINT DF_SalesOrderHeader_ModifiedDate DEFAULT (GETDATE()),
    CONSTRAINT PK_SalesOrderHeader_SalesOrderID PRIMARY KEY CLUSTERED (SalesOrderID),
    CONSTRAINT FK_SalesOrderHeader_Customer FOREIGN KEY (CustomerID) REFERENCES Sales.Customer(CustomerID),
    CONSTRAINT FK_SalesOrderHeader_SalesTerritory FOREIGN KEY (TerritoryID) REFERENCES Sales.SalesTerritory(TerritoryID)
);

CREATE NONCLUSTERED INDEX IX_SalesOrderHeader_CustomerID ON Sales.SalesOrderHeader(CustomerID);
CREATE NONCLUSTERED INDEX IX_SalesOrderHeader_TerritoryID ON Sales.SalesOrderHeader(TerritoryID);
CREATE NONCLUSTERED INDEX IX_SalesOrderHeader_OrderDate ON Sales.SalesOrderHeader(OrderDate);

-- 11. Sales.SpecialOfferProduct (untuk Latihan 7 Composite Join)
CREATE TABLE Sales.SpecialOfferProduct
(
    SpecialOfferID INT          NOT NULL,
    ProductID      INT          NOT NULL,
    CardType       NVARCHAR(50) NOT NULL CONSTRAINT DF_SpecialOfferProduct_CardType DEFAULT (N'Standard'),
    ModifiedDate   DATETIME     NOT NULL CONSTRAINT DF_SpecialOfferProduct_ModifiedDate DEFAULT (GETDATE()),
    CONSTRAINT PK_SpecialOfferProduct_SpecialOfferID_ProductID PRIMARY KEY CLUSTERED (SpecialOfferID, ProductID),
    CONSTRAINT FK_SpecialOfferProduct_Product FOREIGN KEY (ProductID) REFERENCES Production.Product(ProductID)
);

-- 12. Sales.SalesOrderDetail
CREATE TABLE Sales.SalesOrderDetail
(
    SalesOrderID       INT      NOT NULL,
    SalesOrderDetailID INT      NOT NULL IDENTITY(1, 1),
    OrderQty           SMALLINT NOT NULL,
    ProductID          INT      NOT NULL,
    SpecialOfferID     INT      NOT NULL CONSTRAINT DF_SalesOrderDetail_SpecialOfferID DEFAULT (1),
    UnitPrice          MONEY    NOT NULL,
    UnitPriceDiscount  MONEY    NOT NULL CONSTRAINT DF_SalesOrderDetail_UnitPriceDiscount DEFAULT (0.00),
    LineTotal          AS (ISNULL((UnitPrice * ((1.0) - UnitPriceDiscount)) * OrderQty, (0.0))),
    ModifiedDate       DATETIME NOT NULL CONSTRAINT DF_SalesOrderDetail_ModifiedDate DEFAULT (GETDATE()),
    CONSTRAINT PK_SalesOrderDetail_SalesOrderID_SalesOrderDetailID PRIMARY KEY CLUSTERED (SalesOrderID, SalesOrderDetailID),
    CONSTRAINT FK_SalesOrderDetail_SalesOrderHeader FOREIGN KEY (SalesOrderID) REFERENCES Sales.SalesOrderHeader(SalesOrderID),
    CONSTRAINT FK_SalesOrderDetail_SpecialOfferProduct FOREIGN KEY (SpecialOfferID, ProductID) REFERENCES Sales.SpecialOfferProduct(SpecialOfferID, ProductID),
    CONSTRAINT CK_SalesOrderDetail_OrderQty CHECK (OrderQty > 0),
    CONSTRAINT CK_SalesOrderDetail_UnitPrice CHECK (UnitPrice >= 0.00),
    CONSTRAINT CK_SalesOrderDetail_UnitPriceDiscount CHECK (UnitPriceDiscount >= 0.00 AND UnitPriceDiscount <= 1.00)
);

CREATE NONCLUSTERED INDEX IX_SalesOrderDetail_ProductID ON Sales.SalesOrderDetail(ProductID);
CREATE NONCLUSTERED INDEX IX_SalesOrderDetail_SpecialOfferID ON Sales.SalesOrderDetail(SpecialOfferID);
GO

---------------------------------------------------------------------
-- Populate Tables
---------------------------------------------------------------------
SET NOCOUNT ON;

-- Populate HumanResources.Department
SET IDENTITY_INSERT HumanResources.Department ON;
INSERT INTO HumanResources.Department (DepartmentID, Name, GroupName) VALUES (1, N'Engineering', N'Research and Development');
INSERT INTO HumanResources.Department (DepartmentID, Name, GroupName) VALUES (2, N'Tool Design', N'Research and Development');
INSERT INTO HumanResources.Department (DepartmentID, Name, GroupName) VALUES (3, N'Sales', N'Sales and Marketing');
INSERT INTO HumanResources.Department (DepartmentID, Name, GroupName) VALUES (4, N'Marketing', N'Sales and Marketing');
INSERT INTO HumanResources.Department (DepartmentID, Name, GroupName) VALUES (5, N'Purchasing', N'Inventory Management');
INSERT INTO HumanResources.Department (DepartmentID, Name, GroupName) VALUES (6, N'Research and Development', N'Research and Development');
INSERT INTO HumanResources.Department (DepartmentID, Name, GroupName) VALUES (7, N'Production', N'Manufacturing');
INSERT INTO HumanResources.Department (DepartmentID, Name, GroupName) VALUES (8, N'Production Control', N'Manufacturing');
INSERT INTO HumanResources.Department (DepartmentID, Name, GroupName) VALUES (9, N'Human Resources', N'Executive General and Administration');
INSERT INTO HumanResources.Department (DepartmentID, Name, GroupName) VALUES (10, N'Finance', N'Executive General and Administration');
INSERT INTO HumanResources.Department (DepartmentID, Name, GroupName) VALUES (11, N'Information Services', N'Executive General and Administration');
INSERT INTO HumanResources.Department (DepartmentID, Name, GroupName) VALUES (12, N'Document Control', N'Quality Assurance');
INSERT INTO HumanResources.Department (DepartmentID, Name, GroupName) VALUES (13, N'Quality Assurance', N'Quality Assurance');
INSERT INTO HumanResources.Department (DepartmentID, Name, GroupName) VALUES (14, N'Facilities and Maintenance', N'Executive General and Administration');
INSERT INTO HumanResources.Department (DepartmentID, Name, GroupName) VALUES (15, N'Shipping and Receiving', N'Inventory Management');
INSERT INTO HumanResources.Department (DepartmentID, Name, GroupName) VALUES (16, N'Executive', N'Executive General and Administration');
SET IDENTITY_INSERT HumanResources.Department OFF;
GO

-- Populate HumanResources.Shift
SET IDENTITY_INSERT HumanResources.Shift ON;
INSERT INTO HumanResources.Shift (ShiftID, Name, StartTime, EndTime) VALUES (1, N'Day', '07:00:00', '15:00:00');
INSERT INTO HumanResources.Shift (ShiftID, Name, StartTime, EndTime) VALUES (2, N'Evening', '15:00:00', '23:00:00');
INSERT INTO HumanResources.Shift (ShiftID, Name, StartTime, EndTime) VALUES (3, N'Night', '23:00:00', '07:00:00');
SET IDENTITY_INSERT HumanResources.Shift OFF;
GO

-- Populate HumanResources.Employee
SET IDENTITY_INSERT HumanResources.Employee ON;
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (1, N'100013791', N'adventure-works\emp001', N'Chief Executive Officer', '1984-10-24', N'M', N'F', '2019-06-09', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (2, N'100027582', N'adventure-works\emp002', N'Vice President of Engineering', '1974-04-23', N'S', N'F', '2020-01-14', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (3, N'100041373', N'adventure-works\emp003', N'Engineering Manager', '1991-05-01', N'S', N'F', '2019-08-15', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (4, N'100055164', N'adventure-works\emp004', N'Engineering Manager', '1988-05-18', N'S', N'F', '2018-05-09', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (5, N'100068955', N'adventure-works\emp005', N'Senior Tool Designer', '1986-12-03', N'S', N'M', '2020-09-06', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (6, N'100082746', N'adventure-works\emp006', N'Senior Tool Designer', '1990-08-20', N'M', N'M', '2016-05-23', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (7, N'100096537', N'adventure-works\emp007', N'Design Engineer', '1976-07-30', N'S', N'F', '2016-06-22', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (8, N'100110328', N'adventure-works\emp008', N'Design Engineer', '1983-01-26', N'S', N'F', '2016-03-16', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (9, N'100124119', N'adventure-works\emp009', N'Design Engineer', '1982-01-08', N'S', N'M', '2022-03-16', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (10, N'100137910', N'adventure-works\emp010', N'Design Engineer', '1970-12-03', N'M', N'F', '2016-05-23', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (11, N'100151701', N'adventure-works\emp011', N'Research and Development Manager', '1976-01-16', N'S', N'M', '2020-12-13', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (12, N'100165492', N'adventure-works\emp012', N'Research and Development Engineer', '1988-03-15', N'M', N'M', '2022-08-02', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (13, N'100179283', N'adventure-works\emp013', N'Research and Development Engineer', '1977-01-02', N'S', N'F', '2018-03-31', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (14, N'100193074', N'adventure-works\emp014', N'Research and Development Engineer', '1986-10-11', N'M', N'M', '2021-04-25', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (15, N'100206865', N'adventure-works\emp015', N'Production Control Manager', '1993-04-04', N'M', N'M', '2019-04-22', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (16, N'100220656', N'adventure-works\emp016', N'Production Supervisor - WC60', '1972-09-25', N'S', N'M', '2016-02-14', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (17, N'100234447', N'adventure-works\emp017', N'Production Supervisor - WC60', '1985-01-29', N'S', N'F', '2022-11-24', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (18, N'100248238', N'adventure-works\emp018', N'Production Supervisor - WC60', '1993-01-14', N'M', N'M', '2018-02-18', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (19, N'100262029', N'adventure-works\emp019', N'Production Technician - WC60', '1982-10-28', N'S', N'F', '2022-04-21', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (20, N'100275820', N'adventure-works\emp020', N'Production Technician - WC60', '1983-11-14', N'S', N'F', '2023-01-10', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (21, N'100289611', N'adventure-works\emp021', N'Production Technician - WC60', '1978-04-21', N'S', N'F', '2020-07-28', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (22, N'100303402', N'adventure-works\emp022', N'Production Technician - WC60', '1977-04-11', N'M', N'F', '2019-06-13', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (23, N'100317193', N'adventure-works\emp023', N'Production Technician - WC60', '1994-07-01', N'S', N'F', '2022-10-29', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (24, N'100330984', N'adventure-works\emp024', N'Production Technician - WC60', '1977-04-17', N'M', N'M', '2016-10-09', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (25, N'100344775', N'adventure-works\emp025', N'Production Technician - WC60', '1989-05-15', N'S', N'M', '2022-12-09', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (26, N'100358566', N'adventure-works\emp026', N'Production Technician - WC60', '1990-04-04', N'M', N'M', '2016-12-30', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (27, N'100372357', N'adventure-works\emp027', N'Production Technician - WC50', '1987-06-26', N'S', N'M', '2021-05-13', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (28, N'100386148', N'adventure-works\emp028', N'Production Technician - WC50', '1974-01-11', N'S', N'M', '2021-01-07', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (29, N'100399939', N'adventure-works\emp029', N'Production Technician - WC50', '1985-07-01', N'S', N'F', '2022-10-20', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (30, N'100413730', N'adventure-works\emp030', N'Production Technician - WC50', '1979-09-07', N'M', N'M', '2017-01-03', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (31, N'100427521', N'adventure-works\emp031', N'Production Technician - WC50', '1970-03-27', N'M', N'F', '2021-08-27', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (32, N'100441312', N'adventure-works\emp032', N'Production Technician - WC50', '1992-05-19', N'M', N'M', '2017-08-08', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (33, N'100455103', N'adventure-works\emp033', N'Purchasing Manager', '1974-07-15', N'M', N'F', '2016-05-12', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (34, N'100468894', N'adventure-works\emp034', N'Buyer', '1977-03-08', N'S', N'M', '2018-02-10', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (35, N'100482685', N'adventure-works\emp035', N'Buyer', '1975-06-12', N'M', N'F', '2023-08-14', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (36, N'100496476', N'adventure-works\emp036', N'Buyer', '1974-01-14', N'M', N'M', '2017-04-23', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (37, N'100510267', N'adventure-works\emp037', N'Buyer', '1979-09-23', N'S', N'F', '2019-05-01', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (38, N'100524058', N'adventure-works\emp038', N'Marketing Manager', '1979-10-28', N'M', N'M', '2018-07-30', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (39, N'100537849', N'adventure-works\emp039', N'Marketing Specialist', '1982-03-16', N'M', N'F', '2020-09-07', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (40, N'100551640', N'adventure-works\emp040', N'Marketing Specialist', '1975-10-20', N'S', N'M', '2018-06-30', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (41, N'100565431', N'adventure-works\emp041', N'Marketing Specialist', '1986-06-30', N'S', N'F', '2017-09-10', 0);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (42, N'100579222', N'adventure-works\emp042', N'Sales Manager', '1977-09-29', N'S', N'M', '2016-12-15', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (43, N'100593013', N'adventure-works\emp043', N'Sales Manager', '1984-03-26', N'S', N'M', '2017-08-04', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (44, N'100606804', N'adventure-works\emp044', N'Sales Representative', '1987-07-20', N'M', N'M', '2022-12-31', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (45, N'100620595', N'adventure-works\emp045', N'Sales Representative', '1973-10-19', N'M', N'F', '2022-08-27', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (46, N'100634386', N'adventure-works\emp046', N'Sales Representative', '1992-01-17', N'S', N'F', '2019-06-14', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (47, N'100648177', N'adventure-works\emp047', N'Sales Representative', '1989-11-26', N'S', N'F', '2017-08-06', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (48, N'100661968', N'adventure-works\emp048', N'Sales Representative', '1994-04-06', N'M', N'F', '2019-10-10', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (49, N'100675759', N'adventure-works\emp049', N'Sales Representative', '1988-04-29', N'S', N'M', '2016-05-29', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (50, N'100689550', N'adventure-works\emp050', N'Database Administrator', '1982-06-26', N'M', N'F', '2021-03-10', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (51, N'100703341', N'adventure-works\emp051', N'Database Administrator', '1990-02-09', N'M', N'F', '2020-11-04', 1);
INSERT INTO HumanResources.Employee (BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, MaritalStatus, Gender, HireDate, SalariedFlag) VALUES (52, N'100717132', N'adventure-works\emp052', N'Database Administrator', '1984-10-09', N'S', N'F', '2018-09-10', 1);
SET IDENTITY_INSERT HumanResources.Employee OFF;
GO

-- Populate HumanResources.EmployeeDemo
INSERT INTO HumanResources.EmployeeDemo (BusinessEntityID, EmployeeID, ManagerID, FullName, JobTitle) VALUES (1, 1, NULL, N'Ken Sanchez', N'Chief Executive Officer');
INSERT INTO HumanResources.EmployeeDemo (BusinessEntityID, EmployeeID, ManagerID, FullName, JobTitle) VALUES (2, 2, 1, N'Terri Duffy', N'Vice President of Engineering');
INSERT INTO HumanResources.EmployeeDemo (BusinessEntityID, EmployeeID, ManagerID, FullName, JobTitle) VALUES (3, 3, 1, N'Brian Welcker', N'Vice President of Sales');
INSERT INTO HumanResources.EmployeeDemo (BusinessEntityID, EmployeeID, ManagerID, FullName, JobTitle) VALUES (4, 4, 1, N'Laura Norman', N'Chief Financial Officer');
INSERT INTO HumanResources.EmployeeDemo (BusinessEntityID, EmployeeID, ManagerID, FullName, JobTitle) VALUES (5, 5, 2, N'Roberto Tamburello', N'Engineering Manager');
INSERT INTO HumanResources.EmployeeDemo (BusinessEntityID, EmployeeID, ManagerID, FullName, JobTitle) VALUES (6, 6, 2, N'Dylan Miller', N'Research and Development Manager');
INSERT INTO HumanResources.EmployeeDemo (BusinessEntityID, EmployeeID, ManagerID, FullName, JobTitle) VALUES (7, 7, 3, N'Stephen Jiang', N'North American Sales Manager');
INSERT INTO HumanResources.EmployeeDemo (BusinessEntityID, EmployeeID, ManagerID, FullName, JobTitle) VALUES (8, 8, 3, N'Amy Alberts', N'European Sales Manager');
INSERT INTO HumanResources.EmployeeDemo (BusinessEntityID, EmployeeID, ManagerID, FullName, JobTitle) VALUES (9, 9, 4, N'David Liu', N'Accounts Manager');
INSERT INTO HumanResources.EmployeeDemo (BusinessEntityID, EmployeeID, ManagerID, FullName, JobTitle) VALUES (10, 10, 5, N'Rob Walters', N'Senior Tool Designer');
INSERT INTO HumanResources.EmployeeDemo (BusinessEntityID, EmployeeID, ManagerID, FullName, JobTitle) VALUES (11, 11, 5, N'Gail Erickson', N'Design Engineer');
INSERT INTO HumanResources.EmployeeDemo (BusinessEntityID, EmployeeID, ManagerID, FullName, JobTitle) VALUES (12, 12, 6, N'Jossef Goldberg', N'Design Engineer');
INSERT INTO HumanResources.EmployeeDemo (BusinessEntityID, EmployeeID, ManagerID, FullName, JobTitle) VALUES (13, 13, 7, N'Michael Blythe', N'Sales Representative');
INSERT INTO HumanResources.EmployeeDemo (BusinessEntityID, EmployeeID, ManagerID, FullName, JobTitle) VALUES (14, 14, 7, N'Linda Mitchell', N'Sales Representative');
INSERT INTO HumanResources.EmployeeDemo (BusinessEntityID, EmployeeID, ManagerID, FullName, JobTitle) VALUES (15, 15, 8, N'Jae Pak', N'Sales Representative');
GO

-- Populate Production.ProductCategory
SET IDENTITY_INSERT Production.ProductCategory ON;
INSERT INTO Production.ProductCategory (ProductCategoryID, Name) VALUES (1, N'Bikes');
INSERT INTO Production.ProductCategory (ProductCategoryID, Name) VALUES (2, N'Components');
INSERT INTO Production.ProductCategory (ProductCategoryID, Name) VALUES (3, N'Clothing');
INSERT INTO Production.ProductCategory (ProductCategoryID, Name) VALUES (4, N'Accessories');
SET IDENTITY_INSERT Production.ProductCategory OFF;
GO

-- Populate Production.ProductSubcategory
SET IDENTITY_INSERT Production.ProductSubcategory ON;
INSERT INTO Production.ProductSubcategory (ProductSubcategoryID, ProductCategoryID, Name) VALUES (1, 1, N'Mountain Bikes');
INSERT INTO Production.ProductSubcategory (ProductSubcategoryID, ProductCategoryID, Name) VALUES (2, 1, N'Road Bikes');
INSERT INTO Production.ProductSubcategory (ProductSubcategoryID, ProductCategoryID, Name) VALUES (3, 1, N'Touring Bikes');
INSERT INTO Production.ProductSubcategory (ProductSubcategoryID, ProductCategoryID, Name) VALUES (4, 2, N'Road Frames');
INSERT INTO Production.ProductSubcategory (ProductSubcategoryID, ProductCategoryID, Name) VALUES (5, 2, N'Mountain Frames');
INSERT INTO Production.ProductSubcategory (ProductSubcategoryID, ProductCategoryID, Name) VALUES (6, 2, N'Touring Frames');
INSERT INTO Production.ProductSubcategory (ProductSubcategoryID, ProductCategoryID, Name) VALUES (7, 2, N'Cranksets & Drivetrain');
INSERT INTO Production.ProductSubcategory (ProductSubcategoryID, ProductCategoryID, Name) VALUES (8, 3, N'Jerseys');
INSERT INTO Production.ProductSubcategory (ProductSubcategoryID, ProductCategoryID, Name) VALUES (9, 3, N'Shorts & Tights');
INSERT INTO Production.ProductSubcategory (ProductSubcategoryID, ProductCategoryID, Name) VALUES (10, 3, N'Gloves & Socks');
INSERT INTO Production.ProductSubcategory (ProductSubcategoryID, ProductCategoryID, Name) VALUES (11, 3, N'Vests & Caps');
INSERT INTO Production.ProductSubcategory (ProductSubcategoryID, ProductCategoryID, Name) VALUES (12, 4, N'Helmets');
INSERT INTO Production.ProductSubcategory (ProductSubcategoryID, ProductCategoryID, Name) VALUES (13, 4, N'Tires and Tubes');
INSERT INTO Production.ProductSubcategory (ProductSubcategoryID, ProductCategoryID, Name) VALUES (14, 4, N'Racks, Stands & Bottles');
INSERT INTO Production.ProductSubcategory (ProductSubcategoryID, ProductCategoryID, Name) VALUES (15, 1, N'Electric Bikes');
INSERT INTO Production.ProductSubcategory (ProductSubcategoryID, ProductCategoryID, Name) VALUES (16, 4, N'Smart GPS Computers');
SET IDENTITY_INSERT Production.ProductSubcategory OFF;
GO

-- Populate Production.Product
SET IDENTITY_INSERT Production.Product ON;
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (1, N'Road-150 Black, 44', N'BK-R93B-44', N'Black', 2171.29, 3578.27, N'44', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (2, N'Road-150 Black, 48', N'BK-R93B-48', N'Black', 2171.29, 3578.27, N'48', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (3, N'Road-150 Black, 52', N'BK-R93B-52', N'Black', 2171.29, 3578.27, N'52', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (4, N'Road-150 Black, 56', N'BK-R93B-56', N'Black', 2171.29, 3578.27, N'56', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (5, N'Mountain-100 Black, 38', N'BK-M82B-38', N'Black', 1898.09, 3374.99, N'38', 1, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (6, N'Mountain-100 Black, 42', N'BK-M82B-42', N'Black', 1898.09, 3374.99, N'42', 1, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (7, N'Mountain-100 Black, 44', N'BK-M82B-44', N'Black', 1898.09, 3374.99, N'44', 1, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (8, N'Mountain-100 Black, 48', N'BK-M82B-48', N'Black', 1898.09, 3374.99, N'48', 1, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (9, N'Road-250 Black, 44', N'BK-R89B-44', N'Black', 1554.95, 2443.35, N'44', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (10, N'Road-250 Black, 48', N'BK-R89B-48', N'Black', 1554.95, 2443.35, N'48', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (11, N'Road-250 Black, 52', N'BK-R89B-52', N'Black', 1554.95, 2443.35, N'52', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (12, N'Road-250 Black, 58', N'BK-R89B-58', N'Black', 1554.95, 2443.35, N'58', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (13, N'Mountain-200 Black, 38', N'BK-M68B-38', N'Black', 1251.98, 2294.99, N'38', 1, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (14, N'Mountain-200 Black, 42', N'BK-M68B-42', N'Black', 1251.98, 2294.99, N'42', 1, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (15, N'Mountain-200 Black, 46', N'BK-M68B-46', N'Black', 1251.98, 2294.99, N'46', 1, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (16, N'HL Road Frame - Black, 58', N'FR-R92B-58', N'Black', 1059.31, 1431.50, N'58', 4, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (17, N'HL Road Frame - Black, 62', N'FR-R92B-62', N'Black', 1059.31, 1431.50, N'62', 4, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (18, N'HL Mountain Frame - Black, 42', N'FR-M94B-42', N'Black', 739.04, 1349.60, N'42', 5, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (19, N'Road-550-W Black, 44', N'BK-R64B-44', N'Black', 713.08, 1120.49, N'44', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (20, N'Road-750 Black, 48', N'BK-R19B-48', N'Black', 343.65, 539.99, N'48', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (21, N'Road-750 Black, 52', N'BK-R19B-52', N'Black', 343.65, 539.99, N'52', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (22, N'LL Road Frame - Black, 52', N'FR-R38B-52', N'Black', 204.63, 337.22, N'52', 4, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (23, N'LL Road Frame - Black, 58', N'FR-R38B-58', N'Black', 204.63, 337.22, N'58', 4, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (24, N'Men''s Bib-Shorts, S', N'SB-M891-S', N'Black', 37.12, 89.99, N'S', 9, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (25, N'Men''s Bib-Shorts, M', N'SB-M891-M', N'Black', 37.12, 89.99, N'M', 9, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (26, N'Men''s Bib-Shorts, L', N'SB-M891-L', N'Black', 37.12, 89.99, N'L', 9, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (27, N'Half-Finger Gloves, S', N'GL-H102-S', N'Black', 9.16, 24.49, N'S', 10, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (28, N'Half-Finger Gloves, M', N'GL-H102-M', N'Black', 9.16, 24.49, N'M', 10, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (29, N'Half-Finger Gloves, L', N'GL-H102-L', N'Black', 9.16, 24.49, N'L', 10, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (30, N'Sport-100 Helmet, Black', N'HL-U509', N'Black', 13.09, 34.99, NULL, 12, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (31, N'Road-150 Red, 62', N'BK-R93R-62', N'Red', 2171.29, 3578.27, N'62', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (32, N'Road-150 Red, 44', N'BK-R93R-44', N'Red', 2171.29, 3578.27, N'44', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (33, N'Road-150 Red, 48', N'BK-R93R-48', N'Red', 2171.29, 3578.27, N'48', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (34, N'Road-150 Red, 52', N'BK-R93R-52', N'Red', 2171.29, 3578.27, N'52', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (35, N'Road-150 Red, 56', N'BK-R93R-56', N'Red', 2171.29, 3578.27, N'56', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (36, N'Road-250 Red, 44', N'BK-R89R-44', N'Red', 1518.79, 2443.35, N'44', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (37, N'Road-250 Red, 48', N'BK-R89R-48', N'Red', 1518.79, 2443.35, N'48', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (38, N'Road-250 Red, 52', N'BK-R89R-52', N'Red', 1518.79, 2443.35, N'52', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (39, N'Road-250 Red, 58', N'BK-R89R-58', N'Red', 1554.95, 2443.35, N'58', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (40, N'Road-450 Red, 58', N'BK-R68R-58', N'Red', 884.71, 1457.99, N'58', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (41, N'Road-450 Red, 60', N'BK-R68R-60', N'Red', 884.71, 1457.99, N'60', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (42, N'Road-450 Red, 44', N'BK-R68R-44', N'Red', 884.71, 1457.99, N'44', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (43, N'Road-450 Red, 48', N'BK-R68R-48', N'Red', 884.71, 1457.99, N'48', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (44, N'HL Road Frame - Red, 58', N'FR-R92R-58', N'Red', 1059.31, 1431.50, N'58', 4, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (45, N'HL Road Frame - Red, 62', N'FR-R92R-62', N'Red', 1059.31, 1431.50, N'62', 4, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (46, N'Road-650 Red, 58', N'BK-R50R-58', N'Red', 486.71, 782.99, N'58', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (47, N'Road-650 Red, 60', N'BK-R50R-60', N'Red', 486.71, 782.99, N'60', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (48, N'ML Road Frame - Red, 44', N'FR-R72R-44', N'Red', 352.14, 594.83, N'44', 4, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (49, N'LL Road Frame - Red, 44', N'FR-R38R-44', N'Red', 187.16, 337.22, N'44', 4, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (50, N'LL Road Frame - Red, 52', N'FR-R38R-52', N'Red', 187.16, 337.22, N'52', 4, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (51, N'Sport-100 Helmet, Red', N'HL-U509-R', N'Red', 13.09, 34.99, NULL, 12, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (52, N'Long-Sleeve Logo Jersey, S', N'LJ-0192-S', N'Red', 38.49, 49.99, N'S', 8, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (53, N'Long-Sleeve Logo Jersey, M', N'LJ-0192-M', N'Red', 38.49, 49.99, N'M', 8, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (54, N'Long-Sleeve Logo Jersey, L', N'LJ-0192-L', N'Red', 38.49, 49.99, N'L', 8, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (55, N'Long-Sleeve Logo Jersey, XL', N'LJ-0192-X', N'Red', 38.49, 49.99, N'XL', 8, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (56, N'Road Bottle Cage - Red', N'BC-R205-R', N'Red', 3.37, 8.99, NULL, 14, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (57, N'Mountain-100 Silver, 38', N'BK-M82S-38', N'Silver', 1912.15, 3399.99, N'38', 1, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (58, N'Mountain-100 Silver, 42', N'BK-M82S-42', N'Silver', 1912.15, 3399.99, N'42', 1, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (59, N'Mountain-100 Silver, 44', N'BK-M82S-44', N'Silver', 1912.15, 3399.99, N'44', 1, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (60, N'Mountain-100 Silver, 48', N'BK-M82S-48', N'Silver', 1912.15, 3399.99, N'48', 1, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (61, N'Mountain-200 Silver, 38', N'BK-M68S-38', N'Silver', 1265.62, 2319.99, N'38', 1, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (62, N'Mountain-200 Silver, 42', N'BK-M68S-42', N'Silver', 1265.62, 2319.99, N'42', 1, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (63, N'Mountain-200 Silver, 46', N'BK-M68S-46', N'Silver', 1265.62, 2319.99, N'46', 1, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (64, N'HL Mountain Frame - Silver, 42', N'FR-M94S-42', N'Silver', 747.20, 1364.50, N'42', 5, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (65, N'HL Mountain Frame - Silver, 46', N'FR-M94S-46', N'Silver', 747.20, 1364.50, N'46', 5, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (66, N'Mountain-400-W Silver, 38', N'BK-M38S-38', N'Silver', 419.78, 769.49, N'38', 1, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (67, N'Mountain-400-W Silver, 40', N'BK-M38S-40', N'Silver', 419.78, 769.49, N'40', 1, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (68, N'Mountain-400-W Silver, 42', N'BK-M38S-42', N'Silver', 419.78, 769.49, N'42', 1, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (69, N'Mountain-500 Silver, 40', N'BK-M18S-40', N'Silver', 308.22, 564.99, N'40', 1, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (70, N'Mountain-500 Silver, 44', N'BK-M18S-44', N'Silver', 308.22, 564.99, N'44', 1, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (71, N'ML Mountain Frame - Silver, 38', N'FR-M63S-38', N'Silver', 199.38, 364.09, N'38', 5, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (72, N'ML Mountain Frame - Silver, 42', N'FR-M63S-42', N'Silver', 199.38, 364.09, N'42', 5, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (73, N'LL Mountain Frame - Silver, 40', N'FR-M21S-40', N'Silver', 144.59, 264.05, N'40', 5, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (74, N'LL Mountain Frame - Silver, 44', N'FR-M21S-44', N'Silver', 144.59, 264.05, N'44', 5, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (75, N'HL Crankset', N'CS-9183', N'Silver', 179.82, 404.99, NULL, 7, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (76, N'ML Crankset', N'CS-6583', N'Silver', 113.88, 256.49, NULL, 7, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (77, N'LL Crankset', N'CS-4759', N'Silver', 77.92, 175.49, NULL, 7, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (78, N'Chain', N'CH-0234', N'Silver', 8.99, 20.24, NULL, 7, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (79, N'Rear Derailleur', N'RD-2308', N'Silver', 53.93, 121.46, NULL, 7, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (80, N'Front Derailleur', N'FD-2342', N'Silver', 40.62, 91.49, NULL, 7, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (81, N'Touring-1000 Blue, 46', N'BK-T79U-46', N'Blue', 1481.94, 2384.07, N'46', 3, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (82, N'Touring-1000 Blue, 50', N'BK-T79U-50', N'Blue', 1481.94, 2384.07, N'50', 3, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (83, N'Touring-1000 Blue, 54', N'BK-T79U-54', N'Blue', 1481.94, 2384.07, N'54', 3, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (84, N'Touring-1000 Blue, 60', N'BK-T79U-60', N'Blue', 1481.94, 2384.07, N'60', 3, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (85, N'Touring-2000 Blue, 46', N'BK-T44U-46', N'Blue', 755.15, 1214.85, N'46', 3, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (86, N'Touring-2000 Blue, 50', N'BK-T44U-50', N'Blue', 755.15, 1214.85, N'50', 3, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (87, N'Touring-2000 Blue, 54', N'BK-T44U-54', N'Blue', 755.15, 1214.85, N'54', 3, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (88, N'HL Touring Frame - Blue, 46', N'FR-T98U-46', N'Blue', 601.74, 1003.91, N'46', 6, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (89, N'Touring-3000 Blue, 54', N'BK-T18U-54', N'Blue', 461.44, 742.35, N'54', 3, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (90, N'LL Touring Frame - Blue, 50', N'FR-T67U-50', N'Blue', 199.85, 333.42, N'50', 6, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (91, N'LL Touring Frame - Blue, 54', N'FR-T67U-54', N'Blue', 199.85, 333.42, N'54', 6, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (92, N'Sport-100 Helmet, Blue', N'HL-U509-B', N'Blue', 13.09, 34.99, NULL, 12, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (93, N'Classic Vest, S', N'VE-C304-S', N'Blue', 23.75, 63.50, N'S', 11, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (94, N'Classic Vest, M', N'VE-C304-M', N'Blue', 23.75, 63.50, N'M', 11, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (95, N'Classic Vest, L', N'VE-C304-L', N'Blue', 23.75, 63.50, N'L', 11, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (96, N'Water Bottle - Blue', N'WB-H098-B', N'Blue', 1.87, 4.99, NULL, 14, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (97, N'Touring-1000 Yellow, 46', N'BK-T79Y-46', N'Yellow', 1481.94, 2384.07, N'46', 3, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (98, N'Touring-1000 Yellow, 50', N'BK-T79Y-50', N'Yellow', 1481.94, 2384.07, N'50', 3, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (99, N'Touring-1000 Yellow, 54', N'BK-T79Y-54', N'Yellow', 1481.94, 2384.07, N'54', 3, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (100, N'Road-350-W Yellow, 40', N'BK-R79Y-40', N'Yellow', 1082.51, 1700.99, N'40', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (101, N'Road-350-W Yellow, 44', N'BK-R79Y-44', N'Yellow', 1082.51, 1700.99, N'44', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (102, N'Road-550-W Yellow, 38', N'BK-R64Y-38', N'Yellow', 713.08, 1120.49, N'38', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (103, N'Road-550-W Yellow, 42', N'BK-R64Y-42', N'Yellow', 713.08, 1120.49, N'42', 2, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (104, N'Touring-3000 Yellow, 44', N'BK-T18Y-44', N'Yellow', 461.44, 742.35, N'44', 3, 500, 375, 4, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (105, N'Short-Sleeve Classic Jersey, S', N'SJ-0194-S', N'Yellow', 41.57, 53.99, N'S', 8, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (106, N'Short-Sleeve Classic Jersey, M', N'SJ-0194-M', N'Yellow', 41.57, 53.99, N'M', 8, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (107, N'Short-Sleeve Classic Jersey, L', N'SJ-0194-L', N'Yellow', 41.57, 53.99, N'L', 8, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (108, N'Short-Sleeve Classic Jersey, XL', N'SJ-0194-X', N'Yellow', 41.57, 53.99, N'XL', 8, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (109, N'Mountain Bike Socks, M', N'SO-B909-M', N'White', 3.40, 9.50, N'M', 10, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (110, N'Mountain Bike Socks, L', N'SO-B909-L', N'White', 3.40, 9.50, N'L', 10, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (111, N'Racing Socks, M', N'SO-R809-M', N'White', 3.36, 8.99, N'M', 10, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (112, N'Racing Socks, L', N'SO-R809-L', N'White', 3.36, 8.99, N'L', 10, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (113, N'AWC Logo Cap', N'CA-1098', N'Multi', 6.92, 8.99, NULL, 11, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (114, N'Women''s Tights, S', N'TG-W091-S', N'Multi', 30.93, 74.99, N'S', 9, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (115, N'Women''s Tights, M', N'TG-W091-M', N'Multi', 30.93, 74.99, N'M', 9, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (116, N'Women''s Tights, L', N'TG-W091-L', N'Multi', 30.93, 74.99, N'L', 9, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (117, N'Touring-Panniers, Large', N'PA-T100', N'Grey', 51.56, 125.00, N'L', 14, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (118, N'All-Purpose Bike Stand', N'ST-1401', N'Grey', 59.47, 159.00, NULL, 14, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (119, N'Hitch Rack - 4-Bike', N'RA-H123', N'Grey', 44.88, 120.00, NULL, 14, 500, 375, 1, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (120, N'Adjustable Race', N'AR-5381', NULL, 0.00, 0.00, NULL, NULL, 500, 375, 0, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (121, N'Bearing Ball', N'BA-8327', NULL, 0.00, 0.00, NULL, NULL, 500, 375, 0, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (122, N'BB Ball Bearing', N'BE-2349', NULL, 0.00, 0.00, NULL, NULL, 500, 375, 0, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (123, N'Headset Ball Bearings', N'BE-2908', NULL, 0.00, 0.00, NULL, NULL, 500, 375, 0, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (124, N'Blade', N'BL-2036', NULL, 0.00, 0.00, NULL, NULL, 500, 375, 0, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (125, N'Chainring Bolts', N'CB-2903', NULL, 0.00, 0.00, NULL, NULL, 500, 375, 0, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (126, N'Chainring Nut', N'CN-6137', NULL, 0.00, 0.00, NULL, NULL, 500, 375, 0, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (127, N'Decal 1', N'DC-8732', NULL, 0.00, 0.00, NULL, NULL, 500, 375, 0, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (128, N'Decal 2', N'DC-9824', NULL, 0.00, 0.00, NULL, NULL, 500, 375, 0, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (129, N'Flat Washer 1', N'FW-1000', NULL, 0.00, 0.00, NULL, 14, 500, 375, 0, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (130, N'Hex Nut 5', N'HN-5161', NULL, 0.00, 0.00, NULL, NULL, 500, 375, 0, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (131, N'Lock Ring', N'LR-2398', NULL, 0.00, 0.00, NULL, NULL, 500, 375, 0, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (132, N'HL Road Tire', N'TT-R982', NULL, 12.19, 32.60, NULL, 13, 500, 375, 0, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (133, N'ML Road Tire', N'TT-R981', NULL, 9.35, 24.99, NULL, 13, 500, 375, 0, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (134, N'LL Road Tire', N'TT-R980', NULL, 8.04, 21.49, NULL, 13, 500, 375, 0, '2011-01-01');
INSERT INTO Production.Product (ProductID, Name, ProductNumber, Color, StandardCost, ListPrice, Size, ProductSubcategoryID, SafetyStockLevel, ReorderPoint, DaysToManufacture, SellStartDate) VALUES (135, N'Bike Wash - Dissolver', N'CL-9009', NULL, 2.97, 7.95, NULL, 14, 500, 375, 0, '2011-01-01');
SET IDENTITY_INSERT Production.Product OFF;
GO

-- Populate Sales.SalesTerritory
SET IDENTITY_INSERT Sales.SalesTerritory ON;
INSERT INTO Sales.SalesTerritory (TerritoryID, Name, CountryRegionCode, [Group]) VALUES (1, N'Northwest', N'US', N'North America');
INSERT INTO Sales.SalesTerritory (TerritoryID, Name, CountryRegionCode, [Group]) VALUES (2, N'Northeast', N'US', N'North America');
INSERT INTO Sales.SalesTerritory (TerritoryID, Name, CountryRegionCode, [Group]) VALUES (3, N'Central', N'US', N'North America');
INSERT INTO Sales.SalesTerritory (TerritoryID, Name, CountryRegionCode, [Group]) VALUES (4, N'Southwest', N'US', N'North America');
INSERT INTO Sales.SalesTerritory (TerritoryID, Name, CountryRegionCode, [Group]) VALUES (5, N'Southeast', N'US', N'North America');
INSERT INTO Sales.SalesTerritory (TerritoryID, Name, CountryRegionCode, [Group]) VALUES (6, N'Canada', N'CA', N'North America');
INSERT INTO Sales.SalesTerritory (TerritoryID, Name, CountryRegionCode, [Group]) VALUES (7, N'France', N'FR', N'Europe');
INSERT INTO Sales.SalesTerritory (TerritoryID, Name, CountryRegionCode, [Group]) VALUES (8, N'Germany', N'DE', N'Europe');
INSERT INTO Sales.SalesTerritory (TerritoryID, Name, CountryRegionCode, [Group]) VALUES (9, N'Australia', N'AU', N'Pacific');
INSERT INTO Sales.SalesTerritory (TerritoryID, Name, CountryRegionCode, [Group]) VALUES (10, N'United Kingdom', N'GB', N'Europe');
SET IDENTITY_INSERT Sales.SalesTerritory OFF;
GO

-- Populate Sales.Customer
SET IDENTITY_INSERT Sales.Customer ON;
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (1, N'AW00000001', 1);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (2, N'AW00000002', 2);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (3, N'AW00000003', 3);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (4, N'AW00000004', 4);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (5, N'AW00000005', 5);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (6, N'AW00000006', 6);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (7, N'AW00000007', 7);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (8, N'AW00000008', 8);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (9, N'AW00000009', 9);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (10, N'AW00000010', 10);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (11, N'AW00000011', 1);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (12, N'AW00000012', 2);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (13, N'AW00000013', 3);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (14, N'AW00000014', 4);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (15, N'AW00000015', 5);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (16, N'AW00000016', 6);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (17, N'AW00000017', 7);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (18, N'AW00000018', 8);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (19, N'AW00000019', 9);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (20, N'AW00000020', 10);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (21, N'AW00000021', 1);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (22, N'AW00000022', 2);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (23, N'AW00000023', 3);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (24, N'AW00000024', 4);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (25, N'AW00000025', 5);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (26, N'AW00000026', 6);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (27, N'AW00000027', 7);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (28, N'AW00000028', 8);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (29, N'AW00000029', 9);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (30, N'AW00000030', 10);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (31, N'AW00000031', 1);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (32, N'AW00000032', 2);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (33, N'AW00000033', 3);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (34, N'AW00000034', 4);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (35, N'AW00000035', 5);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (36, N'AW00000036', 6);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (37, N'AW00000037', 7);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (38, N'AW00000038', 8);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (39, N'AW00000039', 9);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (40, N'AW00000040', 10);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (41, N'AW00000041', 1);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (42, N'AW00000042', 2);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (43, N'AW00000043', 3);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (44, N'AW00000044', 4);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (45, N'AW00000045', 5);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (46, N'AW00000046', 6);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (47, N'AW00000047', 7);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (48, N'AW00000048', 8);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (49, N'AW00000049', 9);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (50, N'AW00000050', 10);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (51, N'AW00000051', 1);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (52, N'AW00000052', 2);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (53, N'AW00000053', 3);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (54, N'AW00000054', 4);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (55, N'AW00000055', 5);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (56, N'AW00000056', 6);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (57, N'AW00000057', 7);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (58, N'AW00000058', 8);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (59, N'AW00000059', 9);
INSERT INTO Sales.Customer (CustomerID, AccountNumber, TerritoryID) VALUES (60, N'AW00000060', 10);
SET IDENTITY_INSERT Sales.Customer OFF;
GO

-- Populate Sales.SalesOrderHeader
SET IDENTITY_INSERT Sales.SalesOrderHeader ON;
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43659, '2011-05-31', '2011-06-07', 1, 1, 39848.10, 3187.85, 996.20, 44032.15);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43660, '2013-04-29', '2013-05-11', 51, 1, 399334.93, 31946.79, 9983.37, 441265.09);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43661, '2011-08-22', '2011-08-31', 2, 2, 312382.97, 24990.64, 7809.57, 345183.18);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43662, '2013-02-22', '2013-02-27', 26, 6, 483925.23, 38714.02, 12098.13, 534737.38);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43663, '2012-07-24', '2012-08-02', 16, 6, 329737.58, 26379.01, 8243.44, 364360.03);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43664, '2012-07-05', '2012-07-11', 11, 1, 455871.60, 36469.73, 11396.79, 503738.12);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43665, '2011-04-22', '2011-04-25', 23, 3, 363910.06, 29112.80, 9097.75, 402120.61);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43666, '2013-08-22', '2013-08-28', 29, 9, 390926.00, 31274.08, 9773.15, 431973.23);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43667, '2013-01-26', '2013-02-07', 9, 9, 326338.22, 26107.06, 8158.46, 360603.74);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43668, '2013-01-21', '2013-01-27', 6, 6, 357469.17, 28597.53, 8936.73, 395003.43);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43669, '2011-12-15', '2011-12-24', 31, 1, 354177.16, 28334.17, 8854.43, 391365.76);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43670, '2013-07-10', '2013-07-15', 30, 10, 431324.67, 34505.97, 10783.12, 476613.76);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43671, '2011-08-31', '2011-09-09', 4, 4, 316140.15, 25291.21, 7903.50, 349334.86);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43672, '2012-05-01', '2012-05-06', 2, 2, 413791.14, 33103.29, 10344.78, 457239.21);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43673, '2013-12-10', '2013-12-15', 12, 2, 425098.48, 34007.88, 10627.46, 469733.82);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43674, '2013-07-25', '2013-08-03', 51, 1, 406777.73, 32542.22, 10169.44, 449489.39);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43675, '2012-09-05', '2012-09-12', 41, 1, 338146.52, 27051.72, 8453.66, 373651.89);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43676, '2013-04-22', '2013-04-29', 54, 4, 410284.44, 32822.76, 10257.11, 453364.31);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43677, '2013-04-25', '2013-05-07', 21, 1, 434831.37, 34786.51, 10870.78, 480488.66);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43678, '2013-08-12', '2013-08-24', 29, 9, 357469.17, 28597.53, 8936.73, 395003.43);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43679, '2013-06-25', '2013-06-30', 16, 6, 424919.56, 33993.57, 10622.99, 469536.12);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43680, '2013-03-09', '2013-03-21', 40, 10, 427817.96, 34225.44, 10695.45, 472738.85);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43681, '2011-06-30', '2011-07-12', 26, 6, 437980.25, 35038.42, 10949.51, 483968.18);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43682, '2012-09-15', '2012-09-22', 24, 4, 399334.93, 31946.79, 9983.37, 441265.09);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43683, '2011-05-16', '2011-05-25', 6, 6, 312740.80, 25019.26, 7818.52, 345578.58);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43684, '2011-04-08', '2011-04-17', 5, 5, 462885.01, 37030.80, 11572.13, 511487.94);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43685, '2013-11-17', '2013-11-23', 34, 4, 361190.57, 28895.25, 9029.76, 399115.58);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43686, '2012-04-10', '2012-04-15', 13, 3, 305942.09, 24475.37, 7648.55, 338066.01);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43687, '2012-02-09', '2012-02-18', 27, 7, 405775.82, 32462.07, 10144.40, 448382.29);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43688, '2011-01-12', '2011-01-18', 7, 7, 438338.08, 35067.05, 10958.45, 484363.58);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43689, '2013-10-31', '2013-11-06', 54, 4, 346734.36, 27738.75, 8668.36, 383141.47);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43690, '2013-05-16', '2013-05-21', 40, 10, 418120.85, 33449.67, 10453.02, 462023.54);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43691, '2011-10-06', '2011-10-12', 8, 8, 418657.59, 33492.61, 10466.44, 462616.64);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43692, '2013-03-05', '2013-03-08', 27, 7, 469898.42, 37591.87, 11747.46, 519237.75);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43693, '2013-03-29', '2013-04-01', 12, 2, 413791.14, 33103.29, 10344.78, 457239.21);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43694, '2011-11-29', '2011-12-06', 30, 10, 396114.49, 31689.16, 9902.86, 437706.51);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43695, '2013-04-13', '2013-04-16', 52, 2, 435117.63, 34809.41, 10877.94, 480804.98);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43696, '2011-11-08', '2011-11-14', 42, 2, 371710.69, 29736.86, 9292.77, 410740.32);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43697, '2011-11-04', '2011-11-07', 28, 8, 318823.86, 25505.91, 7970.60, 352300.37);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43698, '2012-07-02', '2012-07-09', 12, 2, 336643.64, 26931.49, 8416.09, 371991.22);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43699, '2013-10-27', '2013-11-02', 9, 9, 399764.32, 31981.15, 9994.11, 441739.58);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43700, '2012-06-24', '2012-06-29', 42, 2, 322044.30, 25763.54, 8051.11, 355858.95);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43701, '2012-06-02', '2012-06-07', 47, 7, 390926.00, 31274.08, 9773.15, 431973.23);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43702, '2011-11-22', '2011-12-01', 36, 6, 390926.00, 31274.08, 9773.15, 431973.23);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43703, '2012-07-17', '2012-07-23', 3, 3, 431324.67, 34505.97, 10783.12, 476613.76);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43704, '2012-01-06', '2012-01-15', 25, 5, 373571.39, 29885.71, 9339.28, 412796.38);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43705, '2011-09-20', '2011-10-02', 10, 10, 315603.41, 25248.27, 7890.09, 348741.77);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43706, '2012-01-17', '2012-01-24', 49, 9, 334926.07, 26794.09, 8373.15, 370093.31);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43707, '2013-02-13', '2013-02-22', 26, 6, 370350.95, 29628.08, 9258.77, 409237.80);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43708, '2012-01-03', '2012-01-15', 45, 5, 396898.82, 31751.91, 9922.47, 438573.20);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43709, '2013-07-20', '2013-07-27', 27, 7, 282486.66, 22598.93, 7062.17, 312147.76);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43710, '2013-12-16', '2013-12-25', 54, 4, 403986.30, 32318.90, 10099.66, 446404.86);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43711, '2012-12-24', '2012-12-27', 9, 9, 456433.65, 36514.69, 11410.84, 504359.18);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43712, '2013-04-29', '2013-05-11', 37, 7, 380361.37, 30428.91, 9509.03, 420299.31);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43713, '2011-02-26', '2011-03-04', 36, 6, 373746.39, 29899.71, 9343.66, 412989.76);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43714, '2011-08-13', '2011-08-19', 8, 8, 403986.30, 32318.90, 10099.66, 446404.86);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43715, '2013-09-24', '2013-09-27', 23, 3, 403513.80, 32281.10, 10087.85, 445882.75);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43716, '2012-11-20', '2012-11-26', 14, 4, 410128.78, 32810.30, 10253.22, 453192.30);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43717, '2011-06-17', '2011-06-24', 35, 5, 360516.43, 28841.31, 9012.91, 398370.65);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43718, '2011-08-21', '2011-08-30', 33, 3, 448873.67, 35909.89, 11221.84, 496005.40);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43719, '2012-07-31', '2012-08-05', 46, 6, 340198.99, 27215.92, 8504.97, 375919.88);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43720, '2013-07-24', '2013-07-31', 37, 7, 445667.43, 35653.39, 11141.69, 492462.51);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43721, '2011-01-22', '2011-01-25', 42, 2, 403513.80, 32281.10, 10087.85, 445882.75);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43722, '2012-01-21', '2012-01-30', 2, 2, 436048.71, 34883.90, 10901.22, 481833.83);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43723, '2013-05-05', '2013-05-10', 22, 2, 391161.34, 31292.91, 9779.03, 432233.28);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43724, '2012-07-31', '2012-08-12', 3, 3, 385761.36, 30860.91, 9644.03, 426266.30);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43725, '2012-08-01', '2012-08-06', 32, 2, 361461.43, 28916.91, 9036.54, 399414.88);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43726, '2011-11-30', '2011-12-12', 40, 10, 317519.06, 25401.52, 7937.98, 350858.56);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43727, '2013-12-20', '2014-01-01', 19, 9, 337161.50, 26972.92, 8429.04, 372563.46);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43728, '2013-11-28', '2013-12-03', 50, 10, 379686.38, 30374.91, 9492.16, 419553.44);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43729, '2013-12-19', '2013-12-22', 54, 4, 311005.33, 24880.43, 7775.13, 343660.89);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43730, '2012-12-13', '2012-12-18', 54, 4, 373611.39, 29888.91, 9340.28, 412840.58);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43731, '2012-03-19', '2012-03-24', 28, 8, 442461.19, 35396.90, 11061.53, 488919.62);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43732, '2012-05-11', '2012-05-17', 18, 8, 48093.61, 3847.49, 1202.34, 53143.44);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43733, '2013-07-15', '2013-07-27', 49, 9, 19237.44, 1539.00, 480.94, 21257.38);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43734, '2012-06-13', '2012-06-20', 24, 4, 35268.65, 2821.49, 881.72, 38971.86);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43735, '2011-01-02', '2011-01-11', 23, 3, 35268.65, 2821.49, 881.72, 38971.86);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43736, '2011-08-23', '2011-08-28', 2, 2, 26999.92, 2159.99, 675.00, 29834.91);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43737, '2011-09-13', '2011-09-18', 38, 8, 13499.96, 1080.00, 337.50, 14917.46);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43738, '2012-08-10', '2012-08-16', 19, 9, 22443.68, 1795.49, 561.09, 24800.26);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43739, '2012-11-15', '2012-11-27', 11, 1, 43874.87, 3509.99, 1096.87, 48481.73);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43740, '2013-08-09', '2013-08-18', 10, 10, 50624.85, 4049.99, 1265.62, 55940.46);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43741, '2011-11-22', '2011-11-29', 21, 1, 50624.85, 4049.99, 1265.62, 55940.46);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43742, '2012-07-11', '2012-07-18', 47, 7, 20249.94, 1620.00, 506.25, 22376.19);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43743, '2013-07-09', '2013-07-21', 29, 9, 35268.65, 2821.49, 881.72, 38971.86);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43744, '2013-05-21', '2013-05-30', 13, 3, 47249.86, 3779.99, 1181.25, 52211.10);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43745, '2012-05-01', '2012-05-08', 18, 8, 33749.90, 2699.99, 843.75, 37293.64);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43746, '2012-06-26', '2012-07-03', 13, 3, 44887.37, 3590.99, 1122.18, 49600.54);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43747, '2013-03-22', '2013-03-28', 23, 3, 38474.89, 3077.99, 961.87, 42514.75);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43748, '2011-05-03', '2011-05-12', 3, 3, 9773.40, 781.87, 244.34, 10799.61);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43749, '2013-09-20', '2013-09-26', 21, 1, 24433.50, 1954.68, 610.84, 26999.02);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43750, '2012-04-05', '2012-04-08', 16, 6, 18569.46, 1485.56, 464.24, 20519.26);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43751, '2013-01-16', '2013-01-25', 7, 7, 34206.90, 2736.55, 855.17, 37798.62);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43752, '2013-03-10', '2013-03-22', 34, 4, 24433.50, 1954.68, 610.84, 26999.02);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43753, '2012-01-08', '2012-01-14', 25, 5, 13927.09, 1114.17, 348.18, 15389.44);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43754, '2012-01-06', '2012-01-18', 27, 7, 9773.40, 781.87, 244.34, 10799.61);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43755, '2011-09-06', '2011-09-15', 7, 7, 31763.55, 2541.08, 794.09, 35098.72);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43756, '2012-09-12', '2012-09-19', 48, 8, 34817.74, 2785.42, 870.44, 38473.60);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43757, '2013-11-24', '2013-12-06', 1, 1, 31763.55, 2541.08, 794.09, 35098.72);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43758, '2013-08-31', '2013-09-07', 1, 1, 14660.10, 1172.81, 366.50, 16199.41);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43759, '2013-01-06', '2013-01-18', 38, 8, 11605.91, 928.47, 290.15, 12824.53);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43760, '2011-04-10', '2011-04-22', 20, 10, 13927.09, 1114.17, 348.18, 15389.44);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43761, '2011-10-20', '2011-10-23', 12, 2, 34817.74, 2785.42, 870.44, 38473.60);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43762, '2013-10-05', '2013-10-08', 52, 2, 36650.25, 2932.02, 916.26, 40498.53);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43763, '2012-07-15', '2012-07-22', 4, 4, 19546.80, 1563.74, 488.67, 21599.21);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43764, '2013-09-05', '2013-09-12', 4, 4, 25533.01, 2042.64, 638.33, 28213.98);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43765, '2012-02-07', '2012-02-19', 13, 3, 20890.64, 1671.25, 522.27, 23084.16);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43766, '2012-07-20', '2012-07-26', 33, 3, 14660.10, 1172.81, 366.50, 16199.41);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43767, '2013-01-30', '2013-02-06', 24, 4, 19546.80, 1563.74, 488.67, 21599.21);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43768, '2013-06-25', '2013-07-04', 48, 8, 25533.01, 2042.64, 638.33, 28213.98);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43769, '2012-03-11', '2012-03-23', 36, 6, 12216.75, 977.34, 305.42, 13499.51);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43770, '2013-02-04', '2013-02-10', 50, 10, 36650.25, 2932.02, 916.26, 40498.53);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43771, '2013-05-05', '2013-05-14', 27, 7, 34206.90, 2736.55, 855.17, 37798.62);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43772, '2013-09-25', '2013-10-01', 4, 4, 18569.46, 1485.56, 464.24, 20519.26);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43773, '2011-03-16', '2011-03-19', 20, 10, 17103.45, 1368.28, 427.59, 18899.32);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43774, '2011-10-15', '2011-10-18', 14, 4, 29320.20, 2345.62, 733.00, 32398.82);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43775, '2012-08-20', '2012-08-27', 25, 5, 27854.19, 2228.34, 696.35, 30778.88);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43776, '2013-08-29', '2013-09-04', 48, 8, 16248.28, 1299.86, 406.21, 17954.35);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43777, '2012-05-28', '2012-06-03', 54, 4, 18569.46, 1485.56, 464.24, 20519.26);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43778, '2011-08-21', '2011-08-30', 20, 10, 16248.28, 1299.86, 406.21, 17954.35);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43779, '2013-08-03', '2013-08-10', 47, 7, 23211.82, 1856.95, 580.30, 25649.07);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43780, '2011-08-07', '2011-08-10', 14, 4, 17441.92, 1395.35, 436.05, 19273.32);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43781, '2011-03-04', '2011-03-10', 10, 10, 10901.20, 872.10, 272.53, 12045.83);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43782, '2013-10-20', '2013-10-25', 39, 9, 34424.85, 2753.99, 860.62, 38039.46);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43783, '2011-09-18', '2011-09-27', 14, 4, 29834.87, 2386.79, 745.87, 32967.53);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43784, '2012-08-17', '2012-08-22', 14, 4, 32129.86, 2570.39, 803.25, 35503.50);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43785, '2012-07-03', '2012-07-15', 34, 4, 30523.37, 2441.87, 763.08, 33728.32);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43786, '2011-11-13', '2011-11-22', 45, 5, 17441.92, 1395.35, 436.05, 19273.32);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43787, '2013-05-22', '2013-05-29', 7, 7, 32129.86, 2570.39, 803.25, 35503.50);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43788, '2013-01-17', '2013-01-22', 20, 10, 32129.86, 2570.39, 803.25, 35503.50);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43789, '2012-03-11', '2012-03-14', 31, 1, 32703.61, 2616.29, 817.59, 36137.49);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43790, '2013-08-27', '2013-09-01', 16, 6, 32129.86, 2570.39, 803.25, 35503.50);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43791, '2013-12-23', '2013-12-30', 13, 3, 16064.93, 1285.19, 401.62, 17751.74);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43792, '2013-06-16', '2013-06-23', 10, 10, 17441.92, 1395.35, 436.05, 19273.32);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43793, '2012-08-26', '2012-08-31', 26, 6, 18359.92, 1468.79, 459.00, 20287.71);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43794, '2011-04-30', '2011-05-05', 34, 4, 26162.89, 2093.03, 654.07, 28909.99);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43795, '2013-04-11', '2013-04-14', 29, 9, 32129.86, 2570.39, 803.25, 35503.50);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43796, '2012-03-26', '2012-04-02', 43, 3, 20654.91, 1652.39, 516.37, 22823.67);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43797, '2013-03-03', '2013-03-06', 46, 6, 21802.40, 1744.19, 545.06, 24091.65);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43798, '2012-04-08', '2012-04-13', 29, 9, 28343.13, 2267.45, 708.58, 31319.16);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43799, '2011-08-13', '2011-08-22', 8, 8, 29834.87, 2386.79, 745.87, 32967.53);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43800, '2013-11-26', '2013-12-05', 27, 7, 26162.89, 2093.03, 654.07, 28909.99);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43801, '2011-07-02', '2011-07-09', 11, 1, 32129.86, 2570.39, 803.25, 35503.50);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43802, '2013-12-19', '2013-12-24', 53, 3, 15261.68, 1220.93, 381.54, 16864.15);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43803, '2012-08-17', '2012-08-29', 17, 7, 29834.87, 2386.79, 745.87, 32967.53);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43804, '2013-10-18', '2013-10-30', 44, 4, 17679.02, 1414.32, 441.98, 19535.32);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43805, '2012-01-16', '2012-01-22', 21, 1, 14959.17, 1196.73, 373.98, 16529.88);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43806, '2013-03-21', '2013-03-30', 12, 2, 8159.55, 652.76, 203.99, 9016.30);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43807, '2011-12-07', '2011-12-19', 8, 8, 10020.50, 801.64, 250.51, 11072.65);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43808, '2013-03-23', '2013-03-28', 49, 9, 11452.00, 916.16, 286.30, 12654.46);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43809, '2013-10-17', '2013-10-29', 49, 9, 8159.55, 652.76, 203.99, 9016.30);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43810, '2011-05-29', '2011-06-03', 14, 4, 16319.10, 1305.53, 407.98, 18032.61);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43811, '2013-05-02', '2013-05-14', 31, 1, 21472.50, 1717.80, 536.81, 23727.11);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43812, '2011-07-03', '2011-07-15', 10, 10, 20398.88, 1631.91, 509.97, 22540.76);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43813, '2011-08-11', '2011-08-17', 4, 4, 10879.40, 870.35, 271.99, 12021.74);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43814, '2012-01-28', '2012-01-31', 48, 8, 6799.63, 543.97, 169.99, 7513.59);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43815, '2013-05-24', '2013-05-30', 51, 1, 8589.00, 687.12, 214.73, 9490.85);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43816, '2011-09-06', '2011-09-12', 13, 3, 9519.48, 761.56, 237.99, 10519.02);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43817, '2012-11-19', '2012-11-26', 29, 9, 12239.32, 979.15, 305.98, 13524.45);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43818, '2012-12-18', '2012-12-23', 8, 8, 15746.50, 1259.72, 393.66, 17399.88);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43819, '2012-05-02', '2012-05-09', 26, 6, 8589.00, 687.12, 214.73, 9490.85);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43820, '2013-02-18', '2013-02-21', 27, 7, 12146.40, 971.71, 303.66, 13421.77);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43821, '2013-11-13', '2013-11-20', 24, 4, 9447.20, 755.78, 236.18, 10439.16);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43822, '2013-03-13', '2013-03-22', 12, 2, 10256.96, 820.56, 256.42, 11333.94);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43823, '2012-08-25', '2012-09-01', 34, 4, 16667.56, 1333.40, 416.69, 18417.65);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43824, '2012-06-15', '2012-06-18', 13, 3, 9447.20, 755.78, 236.18, 10439.16);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43825, '2012-04-25', '2012-04-30', 13, 3, 12146.40, 971.71, 303.66, 13421.77);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43826, '2013-08-27', '2013-09-02', 24, 4, 17544.80, 1403.58, 438.62, 19387.00);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43827, '2011-10-26', '2011-10-31', 7, 7, 6410.60, 512.85, 160.26, 7083.71);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43828, '2012-06-27', '2012-07-06', 42, 2, 11176.76, 894.14, 279.42, 12350.32);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43829, '2013-12-02', '2013-12-14', 13, 3, 11419.73, 913.58, 285.49, 12618.80);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43830, '2011-03-08', '2011-03-11', 35, 5, 12738.08, 1019.05, 318.45, 14075.58);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43831, '2012-04-14', '2012-04-21', 27, 7, 13336.52, 1066.92, 333.41, 14736.85);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43832, '2013-11-13', '2013-11-22', 23, 3, 12472.61, 997.81, 311.82, 13782.24);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43833, '2013-02-08', '2013-02-11', 50, 10, 9403.95, 752.32, 235.10, 10391.38);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43834, '2013-08-07', '2013-08-10', 46, 6, 10609.82, 848.79, 265.25, 11723.86);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43835, '2011-06-24', '2011-07-03', 33, 3, 12715.59, 1017.25, 317.89, 14050.73);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43836, '2011-02-06', '2011-02-12', 18, 8, 12567.10, 1005.37, 314.18, 13886.65);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43837, '2013-12-02', '2013-12-09', 30, 10, 10258.86, 820.71, 256.47, 11336.04);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43838, '2012-01-08', '2012-01-17', 9, 9, 11905.68, 952.45, 297.64, 13155.77);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43839, '2011-06-26', '2011-07-02', 5, 5, 9151.98, 732.16, 228.80, 10112.94);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43840, '2012-06-19', '2012-06-25', 52, 2, 9745.92, 779.67, 243.65, 10769.24);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43841, '2011-02-28', '2011-03-03', 32, 2, 9745.92, 779.67, 243.65, 10769.24);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43842, '2013-05-19', '2013-05-24', 40, 10, 8990.00, 719.20, 224.75, 9933.95);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43843, '2011-06-10', '2011-06-22', 7, 7, 11113.76, 889.10, 277.84, 12280.70);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43844, '2013-07-30', '2013-08-11', 6, 6, 10528.83, 842.31, 263.22, 11634.36);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43845, '2011-10-15', '2011-10-24', 23, 3, 10771.80, 861.74, 269.30, 11902.84);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43846, '2013-06-04', '2013-06-09', 51, 1, 10173.37, 813.87, 254.33, 11241.57);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43847, '2012-11-30', '2012-12-06', 11, 1, 11743.69, 939.50, 293.59, 12976.78);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43848, '2012-05-23', '2012-05-29', 49, 9, 12715.59, 1017.25, 317.89, 14050.73);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43849, '2013-06-13', '2013-06-16', 53, 3, 10942.78, 875.42, 273.57, 12091.77);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43850, '2012-01-11', '2012-01-20', 44, 4, 9475.95, 758.08, 236.90, 10470.93);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43851, '2012-09-20', '2012-10-02', 26, 6, 12652.59, 1012.21, 316.31, 13981.11);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43852, '2012-12-15', '2012-12-24', 24, 4, 10087.88, 807.03, 252.20, 11147.11);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43853, '2011-11-16', '2011-11-28', 25, 5, 11176.76, 894.14, 279.42, 12350.32);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43854, '2011-09-18', '2011-09-25', 15, 5, 11797.69, 943.82, 294.94, 13036.45);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43855, '2011-12-26', '2012-01-07', 30, 10, 9313.97, 745.12, 232.85, 10291.94);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43856, '2012-03-31', '2012-04-05', 26, 6, 11095.77, 887.66, 277.39, 12260.82);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43857, '2012-06-18', '2012-06-21', 54, 4, 10123.88, 809.91, 253.10, 11186.89);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43858, '2012-08-26', '2012-09-07', 24, 4, 2745.33, 219.63, 68.63, 3033.59);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43859, '2011-01-18', '2011-01-23', 30, 10, 3024.51, 241.96, 75.61, 3342.08);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43860, '2013-07-03', '2013-07-08', 43, 3, 2698.80, 215.90, 67.47, 2982.17);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43861, '2011-12-07', '2011-12-19', 41, 1, 2908.19, 232.65, 72.70, 3213.54);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43862, '2013-03-24', '2013-03-27', 48, 8, 2468.59, 197.49, 61.71, 2727.79);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43863, '2011-04-20', '2011-04-25', 42, 2, 3513.09, 281.05, 87.83, 3881.97);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43864, '2012-05-12', '2012-05-15', 54, 4, 2644.92, 211.59, 66.12, 2922.63);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43865, '2013-04-04', '2013-04-09', 13, 3, 2622.88, 209.83, 65.57, 2898.28);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43866, '2013-09-09', '2013-09-12', 49, 9, 3240.03, 259.20, 81.00, 3580.23);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43867, '2013-08-24', '2013-08-27', 9, 9, 3606.15, 288.49, 90.15, 3984.79);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43868, '2013-05-15', '2013-05-24', 54, 4, 2512.67, 201.01, 62.82, 2776.50);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43869, '2013-04-27', '2013-05-02', 7, 7, 2600.84, 208.07, 65.02, 2873.93);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43870, '2012-08-12', '2012-08-19', 19, 9, 3195.95, 255.68, 79.90, 3531.53);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43871, '2011-06-22', '2011-07-01', 2, 2, 3396.76, 271.74, 84.92, 3753.42);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43872, '2013-08-03', '2013-08-10', 33, 3, 2652.27, 212.18, 66.31, 2930.76);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43873, '2013-02-10', '2013-02-22', 1, 1, 3482.48, 278.60, 87.06, 3848.14);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43874, '2013-11-06', '2013-11-11', 1, 1, 3559.62, 284.77, 88.99, 3933.38);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43875, '2011-08-28', '2011-09-03', 23, 3, 2629.00, 210.32, 65.73, 2905.05);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43876, '2013-01-13', '2013-01-25', 50, 10, 2799.21, 223.94, 69.98, 3093.13);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43877, '2013-07-01', '2013-07-13', 41, 1, 2799.21, 223.94, 69.98, 3093.13);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43878, '2013-09-19', '2013-09-24', 46, 6, 674.44, 53.96, 16.86, 745.26);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43879, '2013-07-20', '2013-07-25', 49, 9, 1700.99, 136.08, 42.52, 1879.59);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43880, '2013-01-11', '2013-01-20', 46, 6, 2443.35, 195.47, 61.08, 2699.90);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43881, '2013-02-20', '2013-02-27', 28, 8, 256.49, 20.52, 6.41, 283.42);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43882, '2011-02-07', '2011-02-10', 35, 5, 1431.50, 114.52, 35.79, 1581.81);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43883, '2012-10-19', '2012-10-22', 8, 8, 17.98, 1.44, 0.45, 19.87);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43884, '2011-12-01', '2011-12-04', 2, 2, 121.46, 9.72, 3.04, 134.22);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43885, '2011-04-02', '2011-04-09', 13, 3, 2384.07, 190.73, 59.60, 2634.40);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43886, '2013-09-05', '2013-09-11', 54, 4, 769.49, 61.56, 19.24, 850.29);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43887, '2011-08-16', '2011-08-28', 26, 6, 175.49, 14.04, 4.39, 193.92);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43888, '2013-10-18', '2013-10-23', 3, 3, 674.44, 53.96, 16.86, 745.26);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43889, '2013-06-25', '2013-07-04', 30, 10, 3374.99, 270.00, 84.37, 3729.36);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43890, '2012-02-19', '2012-03-02', 45, 5, 2443.35, 195.47, 61.08, 2699.90);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43891, '2013-08-16', '2013-08-22', 37, 7, 21.49, 1.72, 0.54, 23.75);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43892, '2013-03-29', '2013-04-07', 16, 6, 3578.27, 286.26, 89.46, 3953.99);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43893, '2011-11-19', '2011-11-26', 36, 6, 666.84, 53.35, 16.67, 736.86);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43894, '2011-11-11', '2011-11-18', 42, 2, 1700.99, 136.08, 42.52, 1879.59);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43895, '2012-11-20', '2012-11-25', 11, 1, 3374.99, 270.00, 84.37, 3729.36);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43896, '2012-01-26', '2012-01-31', 18, 8, 564.99, 45.20, 14.12, 624.31);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43897, '2011-03-10', '2011-03-19', 6, 6, 769.49, 61.56, 19.24, 850.29);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43898, '2013-06-10', '2013-06-15', 10, 10, 1079.98, 86.40, 27.00, 1193.38);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43899, '2012-09-17', '2012-09-20', 33, 3, 3374.99, 270.00, 84.37, 3729.36);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43900, '2011-10-13', '2011-10-16', 44, 4, 256.49, 20.52, 6.41, 283.42);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43901, '2013-04-25', '2013-04-28', 20, 10, 49.99, 4.00, 1.25, 55.24);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43902, '2013-06-20', '2013-07-02', 23, 3, 3399.99, 272.00, 85.00, 3756.99);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43903, '2012-11-30', '2012-12-07', 43, 3, 809.98, 64.80, 20.25, 895.03);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43904, '2013-01-14', '2013-01-20', 48, 8, 1120.49, 89.64, 28.01, 1238.14);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43905, '2012-06-12', '2012-06-17', 24, 4, 125.00, 10.00, 3.13, 138.13);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43906, '2013-04-10', '2013-04-15', 19, 9, 2319.99, 185.60, 58.00, 2563.59);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43907, '2011-09-15', '2011-09-20', 30, 10, 1700.99, 136.08, 42.52, 1879.59);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43908, '2013-05-31', '2013-06-05', 34, 4, 4768.14, 381.45, 119.20, 5268.79);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43909, '2013-10-15', '2013-10-21', 18, 8, 1431.50, 114.52, 35.79, 1581.81);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43910, '2011-07-26', '2011-08-07', 14, 4, 53.99, 4.32, 1.35, 59.66);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43911, '2013-08-24', '2013-09-02', 36, 6, 1364.50, 109.16, 34.11, 1507.77);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43912, '2011-11-08', '2011-11-11', 21, 1, 3399.99, 272.00, 85.00, 3756.99);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43913, '2011-09-29', '2011-10-08', 40, 10, 674.44, 53.96, 16.86, 745.26);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43914, '2011-05-24', '2011-05-29', 27, 7, 337.22, 26.98, 8.43, 372.63);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43915, '2012-10-21', '2012-10-24', 54, 4, 74.99, 6.00, 1.87, 82.86);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43916, '2013-01-07', '2013-01-19', 40, 10, 9.50, 0.76, 0.24, 10.50);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43917, '2011-03-15', '2011-03-27', 4, 4, 337.22, 26.98, 8.43, 372.63);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43918, '2011-01-06', '2011-01-18', 14, 4, 107.98, 8.64, 2.70, 119.32);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43919, '2013-05-18', '2013-05-30', 48, 8, 34.99, 2.80, 0.87, 38.66);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43920, '2011-10-10', '2011-10-13', 37, 7, 159.00, 12.72, 3.98, 175.70);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43921, '2011-07-17', '2011-07-22', 30, 10, 564.99, 45.20, 14.12, 624.31);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43922, '2013-10-25', '2013-11-03', 10, 10, 34.99, 2.80, 0.87, 38.66);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43923, '2013-07-20', '2013-07-27', 29, 9, 4768.14, 381.45, 119.20, 5268.79);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43924, '2011-04-25', '2011-04-30', 12, 2, 2443.35, 195.47, 61.08, 2699.90);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43925, '2013-05-24', '2013-05-31', 6, 6, 24.49, 1.96, 0.61, 27.06);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43926, '2013-11-11', '2013-11-14', 26, 6, 1214.85, 97.19, 30.37, 1342.41);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43927, '2013-03-12', '2013-03-18', 52, 2, 74.99, 6.00, 1.87, 82.86);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43928, '2013-07-03', '2013-07-08', 27, 7, 2915.98, 233.28, 72.90, 3222.16);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43929, '2012-02-19', '2012-02-22', 21, 1, 2384.07, 190.73, 59.60, 2634.40);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43930, '2011-12-18', '2011-12-23', 24, 4, 89.99, 7.20, 2.25, 99.44);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43931, '2011-08-29', '2011-09-01', 32, 2, 34.99, 2.80, 0.87, 38.66);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43932, '2013-08-25', '2013-09-06', 14, 4, 1431.50, 114.52, 35.79, 1581.81);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43933, '2011-02-18', '2011-02-27', 20, 10, 2863.00, 229.04, 71.58, 3163.62);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43934, '2011-04-16', '2011-04-21', 6, 6, 24.49, 1.96, 0.61, 27.06);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43935, '2012-03-22', '2012-03-28', 39, 9, 564.99, 45.20, 14.12, 624.31);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43936, '2013-03-07', '2013-03-12', 50, 10, 3578.27, 286.26, 89.46, 3953.99);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43937, '2011-12-23', '2011-12-28', 41, 1, 89.99, 7.20, 2.25, 99.44);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43938, '2013-08-17', '2013-08-23', 46, 6, 97.98, 7.84, 2.45, 108.27);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43939, '2012-08-08', '2012-08-17', 2, 2, 8.81, 0.70, 0.22, 9.73);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43940, '2013-03-23', '2013-04-04', 49, 9, 21.06, 1.68, 0.53, 23.27);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43941, '2011-01-30', '2011-02-11', 16, 6, 1428.83, 114.31, 35.72, 1578.86);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43942, '2013-06-12', '2013-06-17', 8, 8, 3331.99, 266.56, 83.30, 3681.85);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43943, '2011-10-25', '2011-11-06', 33, 3, 2196.16, 175.69, 54.90, 2426.75);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43944, '2012-02-26', '2012-02-29', 31, 1, 3331.99, 266.56, 83.30, 3681.85);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43945, '2012-07-21', '2012-07-24', 5, 5, 3331.99, 266.56, 83.30, 3681.85);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43946, '2011-12-02', '2011-12-05', 18, 8, 2336.39, 186.91, 58.41, 2581.71);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43947, '2011-10-07', '2011-10-10', 7, 7, 34.29, 2.74, 0.86, 37.89);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43948, '2013-07-25', '2013-07-30', 51, 1, 179.32, 14.35, 4.48, 198.15);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43949, '2012-01-05', '2012-01-10', 13, 3, 171.98, 13.76, 4.30, 190.04);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43950, '2013-01-18', '2013-01-25', 41, 1, 330.48, 26.44, 8.26, 365.18);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43951, '2012-02-07', '2012-02-14', 6, 6, 1322.61, 105.81, 33.07, 1461.49);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43952, '2012-06-23', '2012-07-05', 39, 9, 3506.70, 280.54, 87.67, 3874.91);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43953, '2012-03-09', '2012-03-21', 41, 1, 63.90, 5.11, 1.60, 70.61);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43954, '2013-07-18', '2013-07-23', 22, 2, 2336.39, 186.91, 58.41, 2581.71);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43955, '2013-12-21', '2013-12-27', 27, 7, 3506.70, 280.54, 87.67, 3874.91);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43956, '2011-02-03', '2011-02-06', 40, 10, 754.10, 60.33, 18.85, 833.28);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43957, '2013-11-19', '2013-11-25', 48, 8, 1322.61, 105.81, 33.07, 1461.49);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43958, '2011-06-08', '2011-06-13', 42, 2, 48.00, 3.84, 1.20, 53.04);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43959, '2011-08-16', '2011-08-22', 26, 6, 1666.97, 133.36, 41.67, 1842.00);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43960, '2013-07-10', '2013-07-19', 8, 8, 3506.70, 280.54, 87.67, 3874.91);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43961, '2013-01-04', '2013-01-13', 20, 10, 21.06, 1.68, 0.53, 23.27);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43962, '2013-02-25', '2013-03-06', 50, 10, 2394.48, 191.56, 59.86, 2645.90);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43963, '2013-12-02', '2013-12-09', 18, 8, 1107.38, 88.59, 27.68, 1223.65);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43964, '2012-08-07', '2012-08-12', 28, 8, 4.89, 0.39, 0.12, 5.40);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43965, '2011-09-03', '2011-09-15', 18, 8, 3331.99, 266.56, 83.30, 3681.85);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43966, '2013-02-20', '2013-03-04', 13, 3, 3506.70, 280.54, 87.67, 3874.91);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43967, '2011-12-21', '2011-12-27', 21, 1, 1098.08, 87.85, 27.45, 1213.38);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43968, '2011-03-08', '2011-03-15', 2, 2, 48.98, 3.92, 1.22, 54.12);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43969, '2013-07-04', '2013-07-10', 48, 8, 3307.49, 264.60, 82.69, 3654.78);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43970, '2013-09-08', '2013-09-15', 30, 10, 89.66, 7.17, 2.24, 99.07);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43971, '2011-06-24', '2011-07-03', 22, 2, 3331.99, 266.56, 83.30, 3681.85);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43972, '2013-07-17', '2013-07-29', 53, 3, 754.10, 60.33, 18.85, 833.28);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43973, '2012-04-02', '2012-04-09', 46, 6, 653.50, 52.28, 16.34, 722.12);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43974, '2012-11-04', '2012-11-10', 38, 8, 754.10, 60.33, 18.85, 833.28);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43975, '2011-12-20', '2011-12-23', 24, 4, 88.19, 7.06, 2.20, 97.45);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43976, '2013-11-23', '2013-11-29', 37, 7, 119.03, 9.52, 2.98, 131.53);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43977, '2011-07-15', '2011-07-20', 12, 2, 2394.48, 191.56, 59.86, 2645.90);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43978, '2013-05-14', '2013-05-20', 47, 7, 6614.98, 529.20, 165.37, 7309.55);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43979, '2012-02-12', '2012-02-15', 6, 6, 1098.08, 87.85, 27.45, 1213.38);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43980, '2011-02-25', '2011-03-06', 6, 6, 3307.49, 264.60, 82.69, 3654.78);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43981, '2012-11-09', '2012-11-12', 47, 7, 3307.49, 264.60, 82.69, 3654.78);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43982, '2012-11-29', '2012-12-04', 31, 1, 3506.70, 280.54, 87.67, 3874.91);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43983, '2012-01-16', '2012-01-22', 49, 9, 105.82, 8.47, 2.65, 116.94);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43984, '2012-04-10', '2012-04-17', 54, 4, 1402.87, 112.23, 35.07, 1550.17);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43985, '2013-04-25', '2013-05-02', 44, 4, 754.10, 60.33, 18.85, 833.28);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43986, '2013-09-07', '2013-09-16', 50, 10, 3307.49, 264.60, 82.69, 3654.78);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43987, '2013-03-05', '2013-03-14', 51, 1, 396.89, 31.75, 9.92, 438.56);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43988, '2011-05-10', '2011-05-15', 4, 4, 713.62, 57.09, 17.84, 788.55);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43989, '2012-03-15', '2012-03-20', 27, 7, 582.93, 46.63, 14.57, 644.13);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43990, '2013-06-13', '2013-06-22', 17, 7, 1098.08, 87.85, 27.45, 1213.38);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43991, '2012-08-15', '2012-08-20', 49, 9, 4.89, 0.39, 0.12, 5.40);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43992, '2011-10-26', '2011-11-01', 12, 2, 356.81, 28.54, 8.92, 394.27);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43993, '2013-09-05', '2013-09-08', 33, 3, 502.72, 40.22, 12.57, 555.51);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43994, '2013-10-23', '2013-10-29', 47, 7, 73.49, 5.88, 1.84, 81.21);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43995, '2011-11-26', '2011-12-02', 30, 10, 553.69, 44.30, 13.84, 611.83);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43996, '2013-12-16', '2013-12-19', 49, 9, 117.60, 9.41, 2.94, 129.95);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43997, '2013-10-14', '2013-10-19', 11, 1, 2273.59, 181.89, 56.84, 2512.32);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43998, '2012-05-11', '2012-05-20', 17, 7, 3239.94, 259.20, 81.00, 3580.14);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (43999, '2013-09-07', '2013-09-14', 47, 7, 3239.94, 259.20, 81.00, 3580.14);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44000, '2013-11-26', '2013-11-29', 36, 6, 1619.97, 129.60, 40.50, 1790.07);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44001, '2012-05-20', '2012-05-29', 38, 8, 1619.97, 129.60, 40.50, 1790.07);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44002, '2012-12-23', '2012-12-28', 4, 4, 2699.95, 216.00, 67.50, 2983.45);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44003, '2013-11-26', '2013-12-03', 6, 6, 1079.98, 86.40, 27.00, 1193.38);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44004, '2011-09-01', '2011-09-10', 32, 2, 1011.66, 80.93, 25.29, 1117.88);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44005, '2013-09-01', '2013-09-04', 53, 3, 2023.32, 161.87, 50.58, 2235.77);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44006, '2012-02-08', '2012-02-17', 44, 4, 1348.88, 107.91, 33.72, 1490.51);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44007, '2011-09-10', '2011-09-13', 26, 6, 1011.66, 80.93, 25.29, 1117.88);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44008, '2012-05-23', '2012-05-26', 38, 8, 674.44, 53.96, 16.86, 745.26);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44009, '2013-09-09', '2013-09-14', 40, 10, 2023.32, 161.87, 50.58, 2235.77);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44010, '2011-10-29', '2011-11-05', 18, 8, 2348.97, 187.92, 58.72, 2595.61);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44011, '2012-01-11', '2012-01-17', 54, 4, 1565.98, 125.28, 39.15, 1730.41);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44012, '2011-01-23', '2011-01-29', 22, 2, 1565.98, 125.28, 39.15, 1730.41);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44013, '2013-11-17', '2013-11-24', 5, 5, 3914.95, 313.20, 97.87, 4326.02);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44014, '2011-11-03', '2011-11-12', 2, 2, 1565.98, 125.28, 39.15, 1730.41);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44015, '2012-09-15', '2012-09-22', 18, 8, 3131.96, 250.56, 78.30, 3460.82);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44016, '2013-04-23', '2013-05-05', 21, 1, 3568.98, 285.52, 89.22, 3943.72);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44017, '2013-12-26', '2013-12-29', 49, 9, 2974.15, 237.93, 74.35, 3286.43);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44018, '2013-01-20', '2013-01-27', 34, 4, 1189.66, 95.17, 29.74, 1314.57);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44019, '2013-06-02', '2013-06-07', 52, 2, 674.44, 53.96, 16.86, 745.26);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44020, '2012-12-07', '2012-12-10', 47, 7, 1686.10, 134.89, 42.15, 1863.14);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44021, '2013-07-01', '2013-07-10', 15, 5, 1348.88, 107.91, 33.72, 1490.51);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44022, '2013-11-03', '2013-11-10', 6, 6, 1686.10, 134.89, 42.15, 1863.14);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44023, '2011-05-01', '2011-05-08', 7, 7, 2023.32, 161.87, 50.58, 2235.77);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44024, '2011-12-20', '2011-12-27', 27, 7, 674.44, 53.96, 16.86, 745.26);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44025, '2011-11-09', '2011-11-16', 16, 6, 3847.45, 307.80, 96.19, 4251.44);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44026, '2011-11-07', '2011-11-14', 2, 2, 2308.47, 184.68, 57.71, 2550.86);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44027, '2011-05-31', '2011-06-07', 24, 4, 3077.96, 246.24, 76.95, 3401.15);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44028, '2012-02-15', '2012-02-20', 29, 9, 1538.98, 123.12, 38.47, 1700.57);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44029, '2012-10-03', '2012-10-08', 11, 1, 2308.47, 184.68, 57.71, 2550.86);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44030, '2011-12-22', '2011-12-25', 16, 6, 2308.47, 184.68, 57.71, 2550.86);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44031, '2012-04-01', '2012-04-06', 11, 1, 4616.94, 369.36, 115.42, 5101.72);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44032, '2013-08-01', '2013-08-13', 23, 3, 3077.96, 246.24, 76.95, 3401.15);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44033, '2013-09-14', '2013-09-23', 13, 3, 1538.98, 123.12, 38.47, 1700.57);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44034, '2013-05-27', '2013-06-08', 38, 8, 1694.97, 135.60, 42.37, 1872.94);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44035, '2013-07-09', '2013-07-12', 10, 10, 1694.97, 135.60, 42.37, 1872.94);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44036, '2013-03-20', '2013-03-27', 47, 7, 1694.97, 135.60, 42.37, 1872.94);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44037, '2012-06-30', '2012-07-07', 21, 1, 3389.94, 271.20, 84.75, 3745.89);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44038, '2013-01-31', '2013-02-03', 44, 4, 3389.94, 271.20, 84.75, 3745.89);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44039, '2013-08-06', '2013-08-09', 41, 1, 2824.95, 226.00, 70.62, 3121.57);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44040, '2012-09-14', '2012-09-17', 44, 4, 1092.27, 87.38, 27.31, 1206.96);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44041, '2011-01-19', '2011-01-28', 26, 6, 1092.27, 87.38, 27.31, 1206.96);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44042, '2011-09-04', '2011-09-10', 36, 6, 1456.36, 116.51, 36.41, 1609.28);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44043, '2012-03-28', '2012-04-09', 5, 5, 1456.36, 116.51, 36.41, 1609.28);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44044, '2013-04-26', '2013-05-02', 7, 7, 1456.36, 116.51, 36.41, 1609.28);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44045, '2012-08-21', '2012-08-24', 3, 3, 2184.54, 174.76, 54.61, 2413.91);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44046, '2012-03-23', '2012-04-04', 39, 9, 1584.30, 126.74, 39.61, 1750.65);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44047, '2011-01-24', '2011-02-02', 13, 3, 528.10, 42.25, 13.20, 583.55);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44048, '2012-07-08', '2012-07-13', 39, 9, 792.15, 63.37, 19.80, 875.32);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44049, '2013-12-26', '2014-01-07', 39, 9, 1584.30, 126.74, 39.61, 1750.65);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44050, '2012-07-06', '2012-07-11', 16, 6, 528.10, 42.25, 13.20, 583.55);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44051, '2013-07-26', '2013-08-07', 25, 5, 528.10, 42.25, 13.20, 583.55);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44052, '2013-03-01', '2013-03-07', 46, 6, 809.98, 64.80, 20.25, 895.03);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44053, '2012-08-16', '2012-08-21', 16, 6, 1214.97, 97.20, 30.37, 1342.54);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44054, '2012-01-03', '2012-01-12', 19, 9, 2429.94, 194.40, 60.75, 2685.09);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44055, '2012-09-23', '2012-09-26', 18, 8, 1538.94, 123.12, 38.47, 1700.53);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44056, '2012-01-29', '2012-02-05', 15, 5, 1538.94, 123.12, 38.47, 1700.53);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44057, '2013-04-18', '2013-04-25', 21, 1, 1282.45, 102.60, 32.06, 1417.11);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44058, '2012-10-11', '2012-10-18', 39, 9, 6023.46, 481.88, 150.59, 6655.93);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44059, '2013-03-30', '2013-04-04', 49, 9, 6023.46, 481.88, 150.59, 6655.93);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44060, '2011-01-19', '2011-01-31', 20, 10, 6023.46, 481.88, 150.59, 6655.93);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44061, '2011-05-23', '2011-05-28', 22, 2, 2227.05, 178.16, 55.68, 2460.89);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44062, '2011-08-18', '2011-08-25', 36, 6, 3711.75, 296.94, 92.79, 4101.48);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44063, '2013-01-04', '2013-01-13', 37, 7, 4454.10, 356.33, 111.35, 4921.78);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44064, '2013-09-29', '2013-10-06', 14, 4, 1333.68, 106.69, 33.34, 1473.71);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44065, '2013-05-07', '2013-05-14', 14, 4, 666.84, 53.35, 16.67, 736.86);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44066, '2012-11-11', '2012-11-17', 26, 6, 2000.52, 160.04, 50.01, 2210.57);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44067, '2011-10-20', '2011-10-23', 28, 8, 1000.26, 80.02, 25.01, 1105.29);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44068, '2013-03-27', '2013-04-05', 29, 9, 666.84, 53.35, 16.67, 736.86);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44069, '2012-12-20', '2012-12-23', 5, 5, 2000.52, 160.04, 50.01, 2210.57);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44070, '2011-09-03', '2011-09-15', 11, 1, 2227.05, 178.16, 55.68, 2460.89);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44071, '2013-01-23', '2013-01-26', 29, 9, 4454.10, 356.33, 111.35, 4921.78);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44072, '2013-09-17', '2013-09-20', 11, 1, 2227.05, 178.16, 55.68, 2460.89);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44073, '2012-03-07', '2012-03-12', 29, 9, 97.96, 7.84, 2.45, 108.25);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44074, '2012-12-22', '2012-12-25', 23, 3, 122.45, 9.80, 3.06, 135.31);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44075, '2011-10-22', '2011-11-03', 36, 6, 48.98, 3.92, 1.22, 54.12);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44076, '2011-08-23', '2011-09-04', 1, 1, 209.94, 16.80, 5.25, 231.99);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44077, '2011-09-29', '2011-10-04', 6, 6, 209.94, 16.80, 5.25, 231.99);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44078, '2012-03-23', '2012-04-01', 5, 5, 139.96, 11.20, 3.50, 154.66);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44079, '2012-04-30', '2012-05-12', 48, 8, 69.98, 5.60, 1.75, 77.33);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44080, '2011-08-30', '2011-09-08', 28, 8, 139.96, 11.20, 3.50, 154.66);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44081, '2013-04-27', '2013-05-06', 9, 9, 69.98, 5.60, 1.75, 77.33);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44082, '2011-11-11', '2011-11-16', 14, 4, 299.94, 24.00, 7.50, 331.44);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44083, '2012-12-24', '2013-01-02', 51, 1, 299.94, 24.00, 7.50, 331.44);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44084, '2011-02-03', '2011-02-06', 16, 6, 149.97, 12.00, 3.75, 165.72);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44085, '2012-05-04', '2012-05-16', 53, 3, 99.98, 8.00, 2.50, 110.48);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44086, '2013-02-11', '2013-02-18', 50, 10, 249.95, 20.00, 6.25, 276.20);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44087, '2013-05-06', '2013-05-13', 49, 9, 249.95, 20.00, 6.25, 276.20);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44088, '2011-04-29', '2011-05-08', 32, 2, 99.98, 8.00, 2.50, 110.48);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44089, '2013-03-31', '2013-04-12', 9, 9, 149.97, 12.00, 3.75, 165.72);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44090, '2011-01-10', '2011-01-13', 33, 3, 99.98, 8.00, 2.50, 110.48);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44091, '2011-12-27', '2012-01-05', 17, 7, 299.94, 24.00, 7.50, 331.44);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44092, '2013-03-13', '2013-03-16', 36, 6, 249.95, 20.00, 6.25, 276.20);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44093, '2013-12-08', '2013-12-20', 33, 3, 149.97, 12.00, 3.75, 165.72);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44094, '2013-07-06', '2013-07-15', 12, 2, 26.97, 2.16, 0.67, 29.80);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44095, '2013-02-06', '2013-02-09', 43, 3, 35.96, 2.88, 0.90, 39.74);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44096, '2012-02-11', '2012-02-20', 54, 4, 44.95, 3.60, 1.12, 49.67);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44097, '2011-01-25', '2011-02-01', 2, 2, 350.98, 28.08, 8.77, 387.83);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44098, '2012-09-16', '2012-09-23', 18, 8, 526.47, 42.12, 13.16, 581.75);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44099, '2013-12-19', '2013-12-25', 25, 5, 877.45, 70.20, 21.94, 969.59);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44100, '2011-09-11', '2011-09-18', 30, 10, 101.20, 8.10, 2.53, 111.83);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44101, '2012-09-19', '2012-10-01', 48, 8, 40.48, 3.24, 1.01, 44.73);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44102, '2013-12-19', '2013-12-25', 29, 9, 80.96, 6.48, 2.02, 89.46);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44103, '2012-05-17', '2012-05-29', 37, 7, 364.38, 29.15, 9.11, 402.64);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44104, '2013-08-11', '2013-08-20', 17, 7, 607.30, 48.58, 15.18, 671.06);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44105, '2011-05-15', '2011-05-20', 30, 10, 607.30, 48.58, 15.18, 671.06);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44106, '2011-12-08', '2011-12-14', 37, 7, 182.98, 14.64, 4.57, 202.19);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44107, '2013-11-17', '2013-11-22', 41, 1, 274.47, 21.96, 6.86, 303.29);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44108, '2012-09-03', '2012-09-08', 45, 5, 274.47, 21.96, 6.86, 303.29);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44109, '2012-08-12', '2012-08-24', 54, 4, 209.94, 16.80, 5.25, 231.99);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44110, '2012-10-26', '2012-10-29', 27, 7, 104.97, 8.40, 2.62, 115.99);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44111, '2012-08-05', '2012-08-10', 34, 4, 69.98, 5.60, 1.75, 77.33);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44112, '2011-03-14', '2011-03-20', 41, 1, 190.50, 15.24, 4.76, 210.50);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44113, '2012-09-26', '2012-10-01', 48, 8, 254.00, 20.32, 6.35, 280.67);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44114, '2012-07-27', '2012-08-05', 24, 4, 190.50, 15.24, 4.76, 210.50);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44115, '2012-01-26', '2012-01-31', 47, 7, 127.00, 10.16, 3.18, 140.34);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44116, '2013-03-28', '2013-04-03', 14, 4, 317.50, 25.40, 7.94, 350.84);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44117, '2013-06-15', '2013-06-21', 34, 4, 381.00, 30.48, 9.53, 421.01);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44118, '2013-02-18', '2013-02-21', 33, 3, 381.00, 30.48, 9.53, 421.01);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44119, '2013-05-14', '2013-05-26', 28, 8, 127.00, 10.16, 3.18, 140.34);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44120, '2012-01-31', '2012-02-05', 2, 2, 381.00, 30.48, 9.53, 421.01);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44121, '2012-07-02', '2012-07-14', 4, 4, 14.97, 1.20, 0.37, 16.54);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44122, '2012-12-05', '2012-12-14', 18, 8, 24.95, 2.00, 0.62, 27.57);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44123, '2013-08-31', '2013-09-07', 43, 3, 24.95, 2.00, 0.62, 27.57);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44124, '2013-06-26', '2013-07-05', 44, 4, 161.97, 12.96, 4.05, 178.98);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44125, '2013-08-16', '2013-08-22', 31, 1, 269.95, 21.60, 6.75, 298.30);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44126, '2013-08-04', '2013-08-11', 15, 5, 161.97, 12.96, 4.05, 178.98);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44127, '2011-05-20', '2011-05-26', 40, 10, 215.96, 17.28, 5.40, 238.64);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44128, '2012-02-12', '2012-02-15', 24, 4, 107.98, 8.64, 2.70, 119.32);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44129, '2012-09-09', '2012-09-12', 29, 9, 323.94, 25.92, 8.10, 357.96);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44130, '2013-09-06', '2013-09-18', 19, 9, 269.95, 21.60, 6.75, 298.30);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44131, '2013-04-01', '2013-04-08', 47, 7, 269.95, 21.60, 6.75, 298.30);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44132, '2012-06-25', '2012-07-07', 16, 6, 161.97, 12.96, 4.05, 178.98);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44133, '2011-05-21', '2011-05-30', 3, 3, 323.94, 25.92, 8.10, 357.96);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44134, '2012-07-08', '2012-07-17', 1, 1, 323.94, 25.92, 8.10, 357.96);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44135, '2013-12-15', '2013-12-20', 50, 10, 215.96, 17.28, 5.40, 238.64);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44136, '2012-06-01', '2012-06-07', 26, 6, 47.50, 3.80, 1.19, 52.49);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44137, '2011-04-20', '2011-04-29', 42, 2, 28.50, 2.28, 0.71, 31.49);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44138, '2013-03-12', '2013-03-18', 10, 10, 19.00, 1.52, 0.48, 21.00);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44139, '2011-01-16', '2011-01-25', 11, 1, 38.00, 3.04, 0.95, 41.99);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44140, '2012-07-29', '2012-08-10', 53, 3, 47.50, 3.80, 1.19, 52.49);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44141, '2013-11-05', '2013-11-17', 29, 9, 57.00, 4.56, 1.43, 62.99);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44142, '2012-07-27', '2012-08-08', 48, 8, 35.96, 2.88, 0.90, 39.74);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44143, '2013-01-19', '2013-01-24', 54, 4, 26.97, 2.16, 0.67, 29.80);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44144, '2013-01-30', '2013-02-05', 50, 10, 44.95, 3.60, 1.12, 49.67);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44145, '2013-12-20', '2013-12-26', 7, 7, 53.94, 4.32, 1.35, 59.61);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44146, '2011-09-12', '2011-09-24', 42, 2, 17.98, 1.44, 0.45, 19.87);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44147, '2012-05-14', '2012-05-17', 21, 1, 44.95, 3.60, 1.12, 49.67);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44148, '2012-05-12', '2012-05-17', 32, 2, 44.95, 3.60, 1.12, 49.67);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44149, '2012-12-05', '2012-12-11', 35, 5, 26.97, 2.16, 0.67, 29.80);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44150, '2013-02-18', '2013-02-23', 44, 4, 26.97, 2.16, 0.67, 29.80);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44151, '2012-07-15', '2012-07-20', 43, 3, 299.96, 24.00, 7.50, 331.46);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44152, '2012-10-15', '2012-10-27', 19, 9, 299.96, 24.00, 7.50, 331.46);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44153, '2012-07-11', '2012-07-18', 42, 2, 149.98, 12.00, 3.75, 165.73);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44154, '2012-10-24', '2012-10-31', 9, 9, 374.95, 30.00, 9.37, 414.32);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44155, '2012-06-12', '2012-06-21', 46, 6, 449.94, 36.00, 11.25, 497.19);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44156, '2012-05-04', '2012-05-10', 35, 5, 449.94, 36.00, 11.25, 497.19);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44157, '2013-05-24', '2013-05-30', 29, 9, 299.96, 24.00, 7.50, 331.46);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44158, '2011-04-20', '2011-04-25', 43, 3, 224.97, 18.00, 5.62, 248.59);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44159, '2013-03-30', '2013-04-11', 4, 4, 224.97, 18.00, 5.62, 248.59);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44160, '2013-04-27', '2013-05-02', 39, 9, 750.00, 60.00, 18.75, 828.75);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44161, '2013-05-25', '2013-06-03', 5, 5, 500.00, 40.00, 12.50, 552.50);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44162, '2012-04-23', '2012-04-30', 9, 9, 250.00, 20.00, 6.25, 276.25);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44163, '2012-08-16', '2012-08-21', 35, 5, 954.00, 76.32, 23.85, 1054.17);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44164, '2011-01-19', '2011-01-22', 10, 10, 954.00, 76.32, 23.85, 1054.17);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44165, '2012-12-16', '2012-12-21', 47, 7, 954.00, 76.32, 23.85, 1054.17);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44166, '2012-08-22', '2012-09-03', 47, 7, 720.00, 57.60, 18.00, 795.60);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44167, '2013-07-15', '2013-07-27', 36, 6, 240.00, 19.20, 6.00, 265.20);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44168, '2012-08-19', '2012-08-24', 21, 1, 480.00, 38.40, 12.00, 530.40);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44169, '2013-05-11', '2013-05-17', 2, 2, 163.00, 13.04, 4.08, 180.12);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44170, '2011-10-05', '2011-10-10', 42, 2, 97.80, 7.82, 2.45, 108.07);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44171, '2012-03-15', '2012-03-20', 27, 7, 130.40, 10.43, 3.26, 144.09);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44172, '2011-02-07', '2011-02-10', 3, 3, 49.98, 4.00, 1.25, 55.23);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44173, '2012-05-29', '2012-06-10', 44, 4, 124.95, 10.00, 3.12, 138.07);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44174, '2013-04-03', '2013-04-06', 10, 10, 124.95, 10.00, 3.12, 138.07);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44175, '2012-09-13', '2012-09-16', 34, 4, 85.96, 6.88, 2.15, 94.99);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44176, '2011-11-24', '2011-12-06', 14, 4, 85.96, 6.88, 2.15, 94.99);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44177, '2012-01-28', '2012-02-09', 44, 4, 64.47, 5.16, 1.61, 71.24);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44178, '2013-10-15', '2013-10-21', 23, 3, 23.85, 1.91, 0.60, 26.36);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44179, '2011-04-04', '2011-04-11', 41, 1, 31.80, 2.54, 0.80, 35.14);
INSERT INTO Sales.SalesOrderHeader (SalesOrderID, OrderDate, ShipDate, CustomerID, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue) VALUES (44180, '2012-08-14', '2012-08-21', 33, 3, 39.75, 3.18, 0.99, 43.92);
SET IDENTITY_INSERT Sales.SalesOrderHeader OFF;
GO

-- Populate Sales.SpecialOfferProduct
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 1, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 5, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (4, 24, N'Volume Tier 1 (5%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (4, 30, N'Volume Tier 1 (5%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (5, 1, N'Volume Tier 2 (10%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (6, 1, N'Corporate Gold');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (4, 1, N'Volume Tier 1 (5%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (6, 2, N'Corporate Gold');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (5, 2, N'Volume Tier 2 (10%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (4, 2, N'Volume Tier 1 (5%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (6, 3, N'Corporate Gold');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (5, 3, N'Volume Tier 2 (10%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (4, 3, N'Volume Tier 1 (5%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (6, 4, N'Corporate Gold');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (5, 4, N'Volume Tier 2 (10%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (4, 4, N'Volume Tier 1 (5%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (6, 5, N'Corporate Gold');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (5, 5, N'Volume Tier 2 (10%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (4, 5, N'Volume Tier 1 (5%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (4, 6, N'Volume Tier 1 (5%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (6, 6, N'Corporate Gold');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (5, 6, N'Volume Tier 2 (10%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (4, 7, N'Volume Tier 1 (5%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 7, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 8, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (4, 8, N'Volume Tier 1 (5%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 9, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (4, 9, N'Volume Tier 1 (5%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (4, 10, N'Volume Tier 1 (5%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 10, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (4, 11, N'Volume Tier 1 (5%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 11, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (4, 12, N'Volume Tier 1 (5%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 12, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (4, 13, N'Volume Tier 1 (5%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 13, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 14, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (4, 14, N'Volume Tier 1 (5%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 15, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (4, 15, N'Volume Tier 1 (5%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (4, 16, N'Volume Tier 1 (5%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 16, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (4, 17, N'Volume Tier 1 (5%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 17, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 18, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (4, 18, N'Volume Tier 1 (5%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (5, 24, N'Volume Tier 2 (10%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (6, 24, N'Corporate Gold');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (5, 25, N'Volume Tier 2 (10%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (6, 25, N'Corporate Gold');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (5, 26, N'Volume Tier 2 (10%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (6, 26, N'Corporate Gold');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (6, 27, N'Corporate Gold');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (5, 27, N'Volume Tier 2 (10%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (5, 28, N'Volume Tier 2 (10%)');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (6, 28, N'Corporate Gold');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 22, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 100, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 12, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 76, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 45, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 56, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 79, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 97, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 68, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 77, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 7, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 9, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 134, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 4, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 90, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 101, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 5, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 69, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 66, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 20, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 52, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 60, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 75, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 19, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 117, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 63, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 83, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 108, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 65, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 57, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 49, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 50, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 116, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 110, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 106, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 92, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 118, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 51, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 84, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 29, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 86, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 41, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 24, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 30, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 17, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 44, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 70, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 34, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (1, 26, N'No Discount');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 55, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 111, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 134, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 42, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 59, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 103, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 60, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 57, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 84, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 30, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 80, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 77, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 50, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 18, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 1, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 132, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 99, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 33, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 67, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 29, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 100, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 9, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 69, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 96, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 58, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 102, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 133, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 5, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 68, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 90, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 66, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 24, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 79, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 36, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 19, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 4, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 108, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 17, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 6, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 75, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 71, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 48, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 72, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 76, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 115, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 70, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 119, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (2, 61, N'Member Silver');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 20, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 21, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 22, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 23, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 46, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 47, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 48, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 49, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 50, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 66, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 67, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 68, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 69, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 70, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 71, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 72, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 73, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 74, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 75, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 76, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 88, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 89, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 90, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 91, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 104, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 29, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 30, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 51, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 52, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 53, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 54, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 55, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 56, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 77, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 78, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 79, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 80, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 92, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 93, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 94, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 95, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 96, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 105, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 106, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 107, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 108, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 109, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 110, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 111, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 112, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 113, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 114, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 115, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 116, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 117, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 118, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 119, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 132, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 133, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 134, N'Standard Retail');
INSERT INTO Sales.SpecialOfferProduct (SpecialOfferID, ProductID, CardType) VALUES (3, 135, N'Standard Retail');
GO

-- Populate Sales.SalesOrderDetail
SET IDENTITY_INSERT Sales.SalesOrderDetail ON;
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43659, 1, 3, 1, 3, 3578.27, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43659, 2, 8, 5, 3, 3374.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43659, 3, 15, 24, 4, 89.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43659, 4, 25, 30, 4, 34.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43660, 5, 124, 1, 5, 3578.27, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43661, 6, 97, 1, 5, 3578.27, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43662, 7, 138, 1, 6, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43663, 8, 97, 1, 4, 3578.27, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43664, 9, 130, 1, 6, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43665, 10, 113, 1, 5, 3578.27, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43666, 11, 115, 1, 4, 3578.27, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43667, 12, 96, 1, 4, 3578.27, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43668, 13, 111, 1, 5, 3578.27, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43669, 14, 101, 1, 6, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43670, 15, 123, 1, 6, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43671, 16, 93, 1, 4, 3578.27, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43672, 17, 118, 2, 6, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43673, 18, 132, 2, 5, 3578.27, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43674, 19, 116, 2, 6, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43675, 20, 105, 2, 5, 3578.27, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43676, 21, 117, 2, 6, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43677, 22, 124, 2, 6, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43678, 23, 111, 2, 5, 3578.27, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43679, 24, 125, 2, 4, 3578.27, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43680, 25, 122, 2, 6, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43681, 26, 136, 2, 5, 3578.27, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43682, 27, 124, 2, 5, 3578.27, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43683, 28, 92, 2, 4, 3578.27, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43684, 29, 132, 3, 6, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43685, 30, 103, 3, 6, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43686, 31, 95, 3, 5, 3578.27, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43687, 32, 126, 3, 5, 3578.27, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43688, 33, 125, 3, 6, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43689, 34, 102, 3, 4, 3578.27, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43690, 35, 123, 3, 4, 3578.27, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43691, 36, 130, 3, 5, 3578.27, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43692, 37, 134, 3, 6, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43693, 38, 118, 3, 6, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43694, 39, 123, 3, 5, 3578.27, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43695, 40, 128, 3, 4, 3578.27, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43696, 41, 106, 4, 6, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43697, 42, 99, 4, 5, 3578.27, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43698, 43, 96, 4, 6, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43699, 44, 114, 4, 6, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43700, 45, 100, 4, 5, 3578.27, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43701, 46, 115, 4, 4, 3578.27, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43702, 47, 115, 4, 4, 3578.27, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43703, 48, 123, 4, 6, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43704, 49, 116, 4, 5, 3578.27, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43705, 50, 90, 4, 6, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43706, 51, 104, 4, 5, 3578.27, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43707, 52, 115, 4, 5, 3578.27, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43708, 53, 120, 5, 6, 3374.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43709, 54, 93, 5, 5, 3374.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43710, 55, 133, 5, 5, 3374.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43711, 56, 138, 5, 6, 3374.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43712, 57, 115, 5, 6, 3374.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43713, 58, 113, 5, 6, 3374.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43714, 59, 126, 5, 4, 3374.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43715, 60, 122, 5, 6, 3374.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43716, 61, 124, 5, 6, 3374.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43717, 62, 109, 5, 6, 3374.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43718, 63, 140, 5, 4, 3374.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43719, 64, 112, 5, 5, 3374.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43720, 65, 139, 6, 4, 3374.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43721, 66, 122, 6, 6, 3374.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43722, 67, 136, 6, 4, 3374.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43723, 68, 122, 6, 4, 3374.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43724, 69, 127, 6, 5, 3374.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43725, 70, 119, 6, 5, 3374.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43726, 71, 96, 6, 6, 3374.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43727, 72, 111, 6, 5, 3374.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43728, 73, 125, 6, 5, 3374.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43729, 74, 97, 6, 4, 3374.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43730, 75, 123, 6, 5, 3374.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43731, 76, 138, 6, 4, 3374.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43732, 77, 15, 7, 4, 3374.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43733, 78, 6, 7, 4, 3374.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43734, 79, 11, 7, 4, 3374.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43735, 80, 11, 7, 4, 3374.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43736, 81, 8, 7, 3, 3374.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43737, 82, 4, 7, 3, 3374.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43738, 83, 7, 7, 4, 3374.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43739, 84, 13, 7, 3, 3374.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43740, 85, 15, 8, 3, 3374.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43741, 86, 15, 8, 3, 3374.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43742, 87, 6, 8, 3, 3374.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43743, 88, 11, 8, 4, 3374.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43744, 89, 14, 8, 3, 3374.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43745, 90, 10, 8, 3, 3374.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43746, 91, 14, 8, 4, 3374.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43747, 92, 12, 8, 4, 3374.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43748, 93, 4, 9, 3, 2443.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43749, 94, 10, 9, 3, 2443.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43750, 95, 8, 9, 4, 2443.35, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43751, 96, 14, 9, 3, 2443.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43752, 97, 10, 9, 3, 2443.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43753, 98, 6, 9, 4, 2443.35, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43754, 99, 4, 9, 3, 2443.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43755, 100, 13, 9, 3, 2443.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43756, 101, 15, 10, 4, 2443.35, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43757, 102, 13, 10, 3, 2443.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43758, 103, 6, 10, 3, 2443.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43759, 104, 5, 10, 4, 2443.35, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43760, 105, 6, 10, 4, 2443.35, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43761, 106, 15, 10, 4, 2443.35, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43762, 107, 15, 10, 3, 2443.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43763, 108, 8, 10, 3, 2443.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43764, 109, 11, 11, 4, 2443.35, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43765, 110, 9, 11, 4, 2443.35, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43766, 111, 6, 11, 3, 2443.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43767, 112, 8, 11, 3, 2443.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43768, 113, 11, 11, 4, 2443.35, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43769, 114, 5, 11, 3, 2443.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43770, 115, 15, 11, 3, 2443.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43771, 116, 14, 11, 3, 2443.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43772, 117, 8, 12, 4, 2443.35, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43773, 118, 7, 12, 3, 2443.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43774, 119, 12, 12, 3, 2443.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43775, 120, 12, 12, 4, 2443.35, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43776, 121, 7, 12, 4, 2443.35, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43777, 122, 8, 12, 4, 2443.35, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43778, 123, 7, 12, 4, 2443.35, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43779, 124, 10, 12, 4, 2443.35, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43780, 125, 8, 13, 4, 2294.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43781, 126, 5, 13, 4, 2294.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43782, 127, 15, 13, 3, 2294.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43783, 128, 13, 13, 3, 2294.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43784, 129, 14, 13, 3, 2294.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43785, 130, 14, 13, 4, 2294.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43786, 131, 8, 13, 4, 2294.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43787, 132, 14, 13, 3, 2294.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43788, 133, 14, 14, 3, 2294.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43789, 134, 15, 14, 4, 2294.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43790, 135, 14, 14, 3, 2294.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43791, 136, 7, 14, 3, 2294.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43792, 137, 8, 14, 4, 2294.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43793, 138, 8, 14, 3, 2294.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43794, 139, 12, 14, 4, 2294.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43795, 140, 14, 14, 3, 2294.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43796, 141, 9, 15, 3, 2294.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43797, 142, 10, 15, 4, 2294.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43798, 143, 13, 15, 4, 2294.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43799, 144, 13, 15, 3, 2294.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43800, 145, 12, 15, 4, 2294.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43801, 146, 14, 15, 3, 2294.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43802, 147, 7, 15, 4, 2294.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43803, 148, 13, 15, 3, 2294.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43804, 149, 13, 16, 4, 1431.50, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43805, 150, 11, 16, 4, 1431.50, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43806, 151, 6, 16, 4, 1431.50, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43807, 152, 7, 16, 3, 1431.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43808, 153, 8, 16, 3, 1431.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43809, 154, 6, 16, 4, 1431.50, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43810, 155, 12, 16, 4, 1431.50, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43811, 156, 15, 16, 3, 1431.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43812, 157, 15, 17, 4, 1431.50, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43813, 158, 8, 17, 4, 1431.50, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43814, 159, 5, 17, 4, 1431.50, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43815, 160, 6, 17, 3, 1431.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43816, 161, 7, 17, 4, 1431.50, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43817, 162, 9, 17, 4, 1431.50, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43818, 163, 11, 17, 3, 1431.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43819, 164, 6, 17, 3, 1431.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43820, 165, 9, 18, 3, 1349.60, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43821, 166, 7, 18, 3, 1349.60, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43822, 167, 8, 18, 4, 1349.60, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43823, 168, 13, 18, 4, 1349.60, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43824, 169, 7, 18, 3, 1349.60, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43825, 170, 9, 18, 3, 1349.60, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43826, 171, 13, 18, 3, 1349.60, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43827, 172, 5, 18, 4, 1349.60, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43828, 173, 138, 24, 5, 89.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43829, 174, 141, 24, 5, 89.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43830, 175, 149, 24, 6, 89.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43831, 176, 156, 24, 6, 89.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43832, 177, 154, 24, 5, 89.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43833, 178, 110, 24, 6, 89.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43834, 179, 131, 24, 5, 89.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43835, 180, 157, 24, 5, 89.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43836, 181, 147, 24, 6, 89.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43837, 182, 120, 24, 6, 89.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43838, 183, 147, 25, 5, 89.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43839, 184, 113, 25, 5, 89.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43840, 185, 114, 25, 6, 89.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43841, 186, 114, 25, 6, 89.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43842, 187, 111, 25, 5, 89.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43843, 188, 130, 25, 6, 89.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43844, 189, 130, 25, 5, 89.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43845, 190, 133, 25, 5, 89.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43846, 191, 119, 25, 6, 89.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43847, 192, 145, 25, 5, 89.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43848, 193, 157, 26, 5, 89.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43849, 194, 128, 26, 6, 89.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43850, 195, 117, 26, 5, 89.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43851, 196, 148, 26, 6, 89.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43852, 197, 118, 26, 6, 89.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43853, 198, 138, 26, 5, 89.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43854, 199, 138, 26, 6, 89.99, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43855, 200, 115, 26, 5, 89.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43856, 201, 137, 26, 5, 89.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43857, 202, 125, 26, 5, 89.99, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43858, 203, 118, 27, 6, 24.49, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43859, 204, 130, 27, 6, 24.49, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43860, 205, 116, 27, 6, 24.49, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43861, 206, 125, 27, 6, 24.49, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43862, 207, 112, 27, 5, 24.49, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43863, 208, 151, 27, 6, 24.49, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43864, 209, 120, 27, 5, 24.49, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43865, 210, 119, 27, 5, 24.49, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43866, 211, 147, 27, 5, 24.49, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43867, 212, 155, 27, 6, 24.49, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43868, 213, 114, 28, 5, 24.49, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43869, 214, 118, 28, 5, 24.49, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43870, 215, 145, 28, 5, 24.49, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43871, 216, 146, 28, 6, 24.49, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43872, 217, 114, 28, 6, 24.49, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43873, 218, 158, 28, 5, 24.49, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43874, 219, 153, 28, 6, 24.49, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43875, 220, 113, 28, 6, 24.49, 0.05);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43876, 221, 127, 28, 5, 24.49, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43877, 222, 127, 28, 5, 24.49, 0.10);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43878, 223, 2, 22, 1, 337.22, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43879, 224, 1, 100, 1, 1700.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43880, 225, 1, 12, 1, 2443.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43881, 226, 1, 76, 1, 256.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43882, 227, 1, 45, 1, 1431.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43883, 228, 2, 56, 1, 8.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43884, 229, 1, 79, 1, 121.46, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43885, 230, 1, 97, 1, 2384.07, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43886, 231, 1, 68, 1, 769.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43887, 232, 1, 77, 1, 175.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43888, 233, 2, 22, 1, 337.22, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43889, 234, 1, 7, 1, 3374.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43890, 235, 1, 9, 1, 2443.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43891, 236, 1, 134, 1, 21.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43892, 237, 1, 4, 1, 3578.27, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43893, 238, 2, 90, 1, 333.42, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43894, 239, 1, 101, 1, 1700.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43895, 240, 1, 5, 1, 3374.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43896, 241, 1, 69, 1, 564.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43897, 242, 1, 66, 1, 769.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43898, 243, 2, 20, 1, 539.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43899, 244, 1, 7, 1, 3374.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43900, 245, 1, 76, 1, 256.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43901, 246, 1, 52, 1, 49.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43902, 247, 1, 60, 1, 3399.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43903, 248, 2, 75, 1, 404.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43904, 249, 1, 19, 1, 1120.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43905, 250, 1, 117, 1, 125.00, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43906, 251, 1, 63, 1, 2319.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43907, 252, 1, 100, 1, 1700.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43908, 253, 2, 83, 1, 2384.07, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43909, 254, 1, 45, 1, 1431.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43910, 255, 1, 108, 1, 53.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43911, 256, 1, 65, 1, 1364.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43912, 257, 1, 57, 1, 3399.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43913, 258, 2, 49, 1, 337.22, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43914, 259, 1, 50, 1, 337.22, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43915, 260, 1, 116, 1, 74.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43916, 261, 1, 110, 1, 9.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43917, 262, 1, 22, 1, 337.22, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43918, 263, 2, 106, 1, 53.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43919, 264, 1, 92, 1, 34.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43920, 265, 1, 118, 1, 159.00, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43921, 266, 1, 69, 1, 564.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43922, 267, 1, 51, 1, 34.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43923, 268, 2, 84, 1, 2384.07, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43924, 269, 1, 12, 1, 2443.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43925, 270, 1, 29, 1, 24.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43926, 271, 1, 86, 1, 1214.85, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43927, 272, 1, 116, 1, 74.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43928, 273, 2, 41, 1, 1457.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43929, 274, 1, 83, 1, 2384.07, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43930, 275, 1, 24, 1, 89.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43931, 276, 1, 30, 1, 34.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43932, 277, 1, 17, 1, 1431.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43933, 278, 2, 44, 1, 1431.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43934, 279, 1, 29, 1, 24.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43935, 280, 1, 70, 1, 564.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43936, 281, 1, 34, 1, 3578.27, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43937, 282, 1, 26, 1, 89.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43938, 283, 2, 55, 2, 49.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43939, 284, 1, 111, 2, 8.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43940, 285, 1, 134, 2, 21.49, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43941, 286, 1, 42, 2, 1457.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43942, 287, 1, 59, 2, 3399.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43943, 288, 2, 103, 2, 1120.49, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43944, 289, 1, 60, 2, 3399.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43945, 290, 1, 57, 2, 3399.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43946, 291, 1, 84, 2, 2384.07, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43947, 292, 1, 30, 2, 34.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43948, 293, 2, 80, 2, 91.49, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43949, 294, 1, 77, 2, 175.49, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43950, 295, 1, 50, 2, 337.22, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43951, 296, 1, 18, 2, 1349.60, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43952, 297, 1, 1, 2, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43953, 298, 2, 132, 2, 32.60, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43954, 299, 1, 99, 2, 2384.07, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43955, 300, 1, 33, 2, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43956, 301, 1, 67, 2, 769.49, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43957, 302, 1, 18, 2, 1349.60, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43958, 303, 2, 29, 2, 24.49, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43959, 304, 1, 100, 2, 1700.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43960, 305, 1, 33, 2, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43961, 306, 1, 134, 2, 21.49, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43962, 307, 1, 9, 2, 2443.35, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43963, 308, 2, 69, 2, 564.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43964, 309, 1, 96, 2, 4.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43965, 310, 1, 58, 2, 3399.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43966, 311, 1, 1, 2, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43967, 312, 1, 102, 2, 1120.49, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43968, 313, 2, 133, 2, 24.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43969, 314, 1, 5, 2, 3374.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43970, 315, 1, 80, 2, 91.49, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43971, 316, 1, 59, 2, 3399.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43972, 317, 1, 68, 2, 769.49, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43973, 318, 2, 90, 2, 333.42, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43974, 319, 1, 66, 2, 769.49, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43975, 320, 1, 24, 2, 89.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43976, 321, 1, 79, 2, 121.46, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43977, 322, 1, 36, 2, 2443.35, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43978, 323, 2, 5, 2, 3374.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43979, 324, 1, 19, 2, 1120.49, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43980, 325, 1, 5, 2, 3374.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43981, 326, 1, 5, 2, 3374.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43982, 327, 1, 4, 2, 3578.27, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43983, 328, 2, 108, 2, 53.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43984, 329, 1, 17, 2, 1431.50, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43985, 330, 1, 66, 2, 769.49, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43986, 331, 1, 6, 2, 3374.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43987, 332, 1, 75, 2, 404.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43988, 333, 2, 71, 2, 364.09, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43989, 334, 1, 48, 2, 594.83, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43990, 335, 1, 19, 2, 1120.49, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43991, 336, 1, 96, 2, 4.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43992, 337, 1, 72, 2, 364.09, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43993, 338, 2, 76, 2, 256.49, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43994, 339, 1, 115, 2, 74.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43995, 340, 1, 70, 2, 564.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43996, 341, 1, 119, 2, 120.00, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43997, 342, 1, 61, 2, 2319.99, 0.02);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43998, 343, 6, 20, 3, 539.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (43999, 344, 6, 20, 3, 539.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44000, 345, 3, 20, 3, 539.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44001, 346, 3, 21, 3, 539.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44002, 347, 5, 21, 3, 539.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44003, 348, 2, 21, 3, 539.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44004, 349, 3, 22, 3, 337.22, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44005, 350, 6, 22, 3, 337.22, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44006, 351, 4, 22, 3, 337.22, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44007, 352, 3, 23, 3, 337.22, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44008, 353, 2, 23, 3, 337.22, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44009, 354, 6, 23, 3, 337.22, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44010, 355, 3, 46, 3, 782.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44011, 356, 2, 46, 3, 782.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44012, 357, 2, 46, 3, 782.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44013, 358, 5, 47, 3, 782.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44014, 359, 2, 47, 3, 782.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44015, 360, 4, 47, 3, 782.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44016, 361, 6, 48, 3, 594.83, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44017, 362, 5, 48, 3, 594.83, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44018, 363, 2, 48, 3, 594.83, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44019, 364, 2, 49, 3, 337.22, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44020, 365, 5, 49, 3, 337.22, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44021, 366, 4, 49, 3, 337.22, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44022, 367, 5, 50, 3, 337.22, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44023, 368, 6, 50, 3, 337.22, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44024, 369, 2, 50, 3, 337.22, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44025, 370, 5, 66, 3, 769.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44026, 371, 3, 66, 3, 769.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44027, 372, 4, 66, 3, 769.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44028, 373, 2, 67, 3, 769.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44029, 374, 3, 67, 3, 769.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44030, 375, 3, 67, 3, 769.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44031, 376, 6, 68, 3, 769.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44032, 377, 4, 68, 3, 769.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44033, 378, 2, 68, 3, 769.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44034, 379, 3, 69, 3, 564.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44035, 380, 3, 69, 3, 564.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44036, 381, 3, 69, 3, 564.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44037, 382, 6, 70, 3, 564.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44038, 383, 6, 70, 3, 564.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44039, 384, 5, 70, 3, 564.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44040, 385, 3, 71, 3, 364.09, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44041, 386, 3, 71, 3, 364.09, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44042, 387, 4, 71, 3, 364.09, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44043, 388, 4, 72, 3, 364.09, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44044, 389, 4, 72, 3, 364.09, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44045, 390, 6, 72, 3, 364.09, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44046, 391, 6, 73, 3, 264.05, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44047, 392, 2, 73, 3, 264.05, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44048, 393, 3, 73, 3, 264.05, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44049, 394, 6, 74, 3, 264.05, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44050, 395, 2, 74, 3, 264.05, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44051, 396, 2, 74, 3, 264.05, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44052, 397, 2, 75, 3, 404.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44053, 398, 3, 75, 3, 404.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44054, 399, 6, 75, 3, 404.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44055, 400, 6, 76, 3, 256.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44056, 401, 6, 76, 3, 256.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44057, 402, 5, 76, 3, 256.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44058, 403, 6, 88, 3, 1003.91, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44059, 404, 6, 88, 3, 1003.91, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44060, 405, 6, 88, 3, 1003.91, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44061, 406, 3, 89, 3, 742.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44062, 407, 5, 89, 3, 742.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44063, 408, 6, 89, 3, 742.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44064, 409, 4, 90, 3, 333.42, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44065, 410, 2, 90, 3, 333.42, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44066, 411, 6, 90, 3, 333.42, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44067, 412, 3, 91, 3, 333.42, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44068, 413, 2, 91, 3, 333.42, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44069, 414, 6, 91, 3, 333.42, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44070, 415, 3, 104, 3, 742.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44071, 416, 6, 104, 3, 742.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44072, 417, 3, 104, 3, 742.35, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44073, 418, 4, 29, 3, 24.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44074, 419, 5, 29, 3, 24.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44075, 420, 2, 29, 3, 24.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44076, 421, 6, 30, 3, 34.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44077, 422, 6, 30, 3, 34.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44078, 423, 4, 30, 3, 34.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44079, 424, 2, 51, 3, 34.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44080, 425, 4, 51, 3, 34.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44081, 426, 2, 51, 3, 34.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44082, 427, 6, 52, 3, 49.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44083, 428, 6, 52, 3, 49.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44084, 429, 3, 52, 3, 49.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44085, 430, 2, 53, 3, 49.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44086, 431, 5, 53, 3, 49.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44087, 432, 5, 53, 3, 49.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44088, 433, 2, 54, 3, 49.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44089, 434, 3, 54, 3, 49.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44090, 435, 2, 54, 3, 49.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44091, 436, 6, 55, 3, 49.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44092, 437, 5, 55, 3, 49.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44093, 438, 3, 55, 3, 49.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44094, 439, 3, 56, 3, 8.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44095, 440, 4, 56, 3, 8.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44096, 441, 5, 56, 3, 8.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44097, 442, 2, 77, 3, 175.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44098, 443, 3, 77, 3, 175.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44099, 444, 5, 77, 3, 175.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44100, 445, 5, 78, 3, 20.24, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44101, 446, 2, 78, 3, 20.24, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44102, 447, 4, 78, 3, 20.24, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44103, 448, 3, 79, 3, 121.46, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44104, 449, 5, 79, 3, 121.46, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44105, 450, 5, 79, 3, 121.46, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44106, 451, 2, 80, 3, 91.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44107, 452, 3, 80, 3, 91.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44108, 453, 3, 80, 3, 91.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44109, 454, 6, 92, 3, 34.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44110, 455, 3, 92, 3, 34.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44111, 456, 2, 92, 3, 34.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44112, 457, 3, 93, 3, 63.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44113, 458, 4, 93, 3, 63.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44114, 459, 3, 93, 3, 63.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44115, 460, 2, 94, 3, 63.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44116, 461, 5, 94, 3, 63.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44117, 462, 6, 94, 3, 63.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44118, 463, 6, 95, 3, 63.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44119, 464, 2, 95, 3, 63.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44120, 465, 6, 95, 3, 63.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44121, 466, 3, 96, 3, 4.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44122, 467, 5, 96, 3, 4.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44123, 468, 5, 96, 3, 4.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44124, 469, 3, 105, 3, 53.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44125, 470, 5, 105, 3, 53.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44126, 471, 3, 105, 3, 53.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44127, 472, 4, 106, 3, 53.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44128, 473, 2, 106, 3, 53.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44129, 474, 6, 106, 3, 53.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44130, 475, 5, 107, 3, 53.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44131, 476, 5, 107, 3, 53.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44132, 477, 3, 107, 3, 53.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44133, 478, 6, 108, 3, 53.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44134, 479, 6, 108, 3, 53.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44135, 480, 4, 108, 3, 53.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44136, 481, 5, 109, 3, 9.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44137, 482, 3, 109, 3, 9.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44138, 483, 2, 109, 3, 9.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44139, 484, 4, 110, 3, 9.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44140, 485, 5, 110, 3, 9.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44141, 486, 6, 110, 3, 9.50, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44142, 487, 4, 111, 3, 8.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44143, 488, 3, 111, 3, 8.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44144, 489, 5, 111, 3, 8.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44145, 490, 6, 112, 3, 8.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44146, 491, 2, 112, 3, 8.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44147, 492, 5, 112, 3, 8.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44148, 493, 5, 113, 3, 8.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44149, 494, 3, 113, 3, 8.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44150, 495, 3, 113, 3, 8.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44151, 496, 4, 114, 3, 74.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44152, 497, 4, 114, 3, 74.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44153, 498, 2, 114, 3, 74.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44154, 499, 5, 115, 3, 74.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44155, 500, 6, 115, 3, 74.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44156, 501, 6, 115, 3, 74.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44157, 502, 4, 116, 3, 74.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44158, 503, 3, 116, 3, 74.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44159, 504, 3, 116, 3, 74.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44160, 505, 6, 117, 3, 125.00, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44161, 506, 4, 117, 3, 125.00, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44162, 507, 2, 117, 3, 125.00, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44163, 508, 6, 118, 3, 159.00, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44164, 509, 6, 118, 3, 159.00, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44165, 510, 6, 118, 3, 159.00, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44166, 511, 6, 119, 3, 120.00, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44167, 512, 2, 119, 3, 120.00, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44168, 513, 4, 119, 3, 120.00, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44169, 514, 5, 132, 3, 32.60, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44170, 515, 3, 132, 3, 32.60, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44171, 516, 4, 132, 3, 32.60, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44172, 517, 2, 133, 3, 24.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44173, 518, 5, 133, 3, 24.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44174, 519, 5, 133, 3, 24.99, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44175, 520, 4, 134, 3, 21.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44176, 521, 4, 134, 3, 21.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44177, 522, 3, 134, 3, 21.49, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44178, 523, 3, 135, 3, 7.95, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44179, 524, 4, 135, 3, 7.95, 0.00);
INSERT INTO Sales.SalesOrderDetail (SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount) VALUES (44180, 525, 5, 135, 3, 7.95, 0.00);
SET IDENTITY_INSERT Sales.SalesOrderDetail OFF;
GO

PRINT 'Database PBDModul4 (Modul III & IV) berhasil dibuat dan diisi data sampel.';
GO
