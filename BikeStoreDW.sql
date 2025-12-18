-----------------------------------------
--	Bike Store Data Warehouse Project
--  Data Warehouse Implementation
--  Creator: Paridhi Goyal
-- Date: 12/5/2025
-----------------------------------------

-----------------
-- Database Setup
-- Create Database
------------------
USE BikeStore
GO

-----------------------------------------
--  COLLECT: Staging Tables
--  Drop and Create staging tables for all source tables
-----------------------------------------

-- Staging: Brands
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[BrandsStaging]') AND type = N'U')
DROP TABLE [dbo].[BrandsStaging];
GO

CREATE TABLE BrandsStaging(
    brand_id INT,
    brand_name VARCHAR(255)
);

-- Staging: Categories
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[CategoriesStaging]') AND type = N'U')
DROP TABLE [dbo].[CategoriesStaging];
GO

CREATE TABLE CategoriesStaging(
    category_id INT,
    category_name VARCHAR(255)
);

-- Staging: Products
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[ProductsStaging]') AND type = N'U')
DROP TABLE [dbo].[ProductsStaging];
GO

CREATE TABLE ProductsStaging(
    product_id INT,
    product_name VARCHAR(255),
    brand_id INT,
    category_id INT,
    model_year INT,
    list_price DECIMAL(10,2)
);

-- Staging: Stores
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[StoresStaging]') AND type = N'U')
DROP TABLE [dbo].[StoresStaging];
GO

CREATE TABLE StoresStaging(
    store_id INT,
    store_name VARCHAR(255),
    phone VARCHAR(25),
    email VARCHAR(255),
    street VARCHAR(255),
    city VARCHAR(255),
    state VARCHAR(10),
    zip_code VARCHAR(5)
);

-- Staging: Staffs
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[StaffsStaging]') AND type = N'U')
DROP TABLE [dbo].[StaffsStaging];
GO

CREATE TABLE StaffsStaging(
    staff_id INT,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(255),
    phone VARCHAR(25),
    active TINYINT,
    store_id INT,
    manager_id VARCHAR(10)
);

-- Staging: Customers
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[CustomersStaging]') AND type = N'U')
DROP TABLE [dbo].[CustomersStaging];
GO

CREATE TABLE CustomersStaging(
    customer_id INT,
    first_name VARCHAR(255),
    last_name VARCHAR(255),
    phone VARCHAR(25),
    email VARCHAR(255),
    street VARCHAR(255),
    city VARCHAR(255),
    state VARCHAR(10),
    zip_code VARCHAR(5)
);

-- Staging: Orders
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[OrdersStaging]') AND type = N'U')
DROP TABLE [dbo].[OrdersStaging];
GO

CREATE TABLE OrdersStaging(
    order_id INT,
    customer_id INT,
    order_status TINYINT,
    order_date VARCHAR(50),
    required_date VARCHAR(50),
    shipped_date VARCHAR(50),
    store_id INT,
    staff_id INT
);

-- Staging: Order Items
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[OrderItemsStaging]') AND type = N'U')
DROP TABLE [dbo].[OrderItemsStaging];
GO

CREATE TABLE OrderItemsStaging(
    order_id INT,
    item_id INT,
    product_id INT,
    quantity INT,
    list_price DECIMAL(10,2),
    discount DECIMAL(4,2)
);

-- Staging: Stocks
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[StocksStaging]') AND type = N'U')
DROP TABLE [dbo].[StocksStaging];
GO

CREATE TABLE StocksStaging(
    store_id INT,
    product_id INT,
    quantity INT
);

-----------------------------------------
--  BULK INSERT DATA
--  Load CSV files into staging tables
-----------------------------------------

BULK INSERT BrandsStaging
FROM 'C:\Data\BikeStore\brands.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2);

BULK INSERT CategoriesStaging
FROM 'C:\Data\BikeStore\categories.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2);

BULK INSERT ProductsStaging
FROM 'C:\Data\BikeStore\products.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2);

BULK INSERT StoresStaging
FROM 'C:\Data\BikeStore\stores.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2);

BULK INSERT StaffsStaging
FROM 'C:\Data\BikeStore\staffs.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2);

BULK INSERT CustomersStaging
FROM 'C:\Data\BikeStore\customers.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2);

BULK INSERT OrdersStaging
FROM 'C:\Data\BikeStore\orders.csv'
WITH (
    FORMAT = 'CSV', 
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    TABLOCK
);

BULK INSERT OrderItemsStaging
FROM 'C:\Data\BikeStore\order_items.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2);

BULK INSERT StocksStaging
FROM 'C:\Data\BikeStore\stocks.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2);

-----------------------------------------
--  COLLECT: Clean Tables
--  Apply data quality rules
-----------------------------------------

-- Clean: Orders
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[OrdersClean]') AND type = N'U')
DROP TABLE [dbo].[OrdersClean];
GO

CREATE TABLE OrdersClean (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_status TINYINT,
    order_status_desc VARCHAR(20),
    order_date DATE NOT NULL,
    required_date DATE,
    shipped_date DATE,
    store_id INT NOT NULL,
    staff_id INT NOT NULL,
    days_to_ship INT,
    is_on_time BIT
);

INSERT INTO OrdersClean
SELECT 
    order_id,
    customer_id,
    order_status,
    CASE order_status
        WHEN 1 THEN 'Pending'
        WHEN 2 THEN 'Processing'
        WHEN 3 THEN 'Rejected'
        WHEN 4 THEN 'Completed'
    END AS order_status_desc,
    TRY_CONVERT(DATE, order_date) AS order_date,
    TRY_CONVERT(DATE, required_date) AS required_date,
    TRY_CONVERT(DATE, shipped_date) AS shipped_date,
    store_id,
    staff_id,
    DATEDIFF(DAY, TRY_CONVERT(DATE, order_date), ISNULL(TRY_CONVERT(DATE, shipped_date), GETDATE())) AS days_to_ship,
    CASE 
        WHEN TRY_CONVERT(DATE, shipped_date) IS NOT NULL AND TRY_CONVERT(DATE, shipped_date) <= TRY_CONVERT(DATE, required_date) THEN 1
        WHEN TRY_CONVERT(DATE, shipped_date) IS NULL AND TRY_CONVERT(DATE, required_date) >= GETDATE() THEN 1
        ELSE 0
    END AS is_on_time
FROM OrdersStaging
WHERE order_id IS NOT NULL 
    AND customer_id IS NOT NULL
    AND TRY_CONVERT(DATE, order_date) IS NOT NULL
    AND store_id IS NOT NULL
    AND staff_id IS NOT NULL
    AND order_status IN (1,2,3,4);

-- Clean: Order Items
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[OrderItemsClean]') AND type = N'U')
DROP TABLE [dbo].[OrderItemsClean];
GO

CREATE TABLE OrderItemsClean (
    order_id INT,
    item_id INT,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    list_price DECIMAL(10,2) NOT NULL,
    discount DECIMAL(4,2),
    sale_price DECIMAL(10,2),
    line_total DECIMAL(12,2),
    PRIMARY KEY (order_id, item_id)
);

INSERT INTO OrderItemsClean
SELECT 
    order_id,
    item_id,
    product_id,
    quantity,
    list_price,
    ISNULL(discount, 0) AS discount,
    list_price * (1 - ISNULL(discount, 0)) AS sale_price,
    quantity * list_price * (1 - ISNULL(discount, 0)) AS line_total
FROM OrderItemsStaging
WHERE order_id IS NOT NULL
    AND item_id IS NOT NULL
    AND product_id IS NOT NULL
    AND quantity > 0
    AND list_price > 0
    AND discount BETWEEN 0 AND 1;

SELECT COUNT(*) AS CleanOrdersCount FROM OrdersClean;
SELECT COUNT(*) AS CleanOrderItemsCount FROM OrderItemsClean;

-----------------------------------------
--  ORGANIZE: Drop existing DW tables
-----------------------------------------

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[factSales]') AND type = N'U')
    DROP TABLE factSales;
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[dimDate]') AND type = N'U')
    DROP TABLE dimDate;
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[dimProduct]') AND type = N'U')
    DROP TABLE dimProduct;
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[dimCustomer]') AND type = N'U')
    DROP TABLE dimCustomer;
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[dimStore]') AND type = N'U')
    DROP TABLE dimStore;
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[dimStaff]') AND type = N'U')
    DROP TABLE dimStaff;
GO

-----------------------------------------
--  Dimension: Date
-----------------------------------------
CREATE TABLE dimDate(
    DateKey INT IDENTITY(1,1)
        CONSTRAINT PK_dimDate PRIMARY KEY CLUSTERED,
    Date DATE UNIQUE,
    Year INT,
    Quarter INT,
    QuarterName VARCHAR(10),
    Month INT,
    MonthName VARCHAR(20),
    Week INT,
    DayOfYear INT,
    DayOfMonth INT,
    DayOfWeek INT,
    DayName VARCHAR(20),
    IsWeekend BIT,
    Season VARCHAR(10)
);

-- Populate Date dimension
DECLARE @StartDate DATE = '2016-01-01';
DECLARE @EndDate DATE = '2025-12-31';

WHILE @StartDate <= @EndDate
BEGIN
    INSERT INTO dimDate (Date, Year, Quarter, QuarterName, Month, MonthName, Week, 
                         DayOfYear, DayOfMonth, DayOfWeek, DayName, IsWeekend, Season)
    VALUES (
        @StartDate,
        YEAR(@StartDate),
        DATEPART(QUARTER, @StartDate),
        'Q' + CAST(DATEPART(QUARTER, @StartDate) AS VARCHAR(1)),
        MONTH(@StartDate),
        DATENAME(MONTH, @StartDate),
        DATEPART(WEEK, @StartDate),
        DATEPART(DAYOFYEAR, @StartDate),
        DAY(@StartDate),
        DATEPART(WEEKDAY, @StartDate),
        DATENAME(WEEKDAY, @StartDate),
        CASE WHEN DATEPART(WEEKDAY, @StartDate) IN (1, 7) THEN 1 ELSE 0 END,
        CASE 
            WHEN MONTH(@StartDate) IN (12, 1, 2) THEN 'Winter'
            WHEN MONTH(@StartDate) IN (3, 4, 5) THEN 'Spring'
            WHEN MONTH(@StartDate) IN (6, 7, 8) THEN 'Summer'
            ELSE 'Fall'
        END
    );
    SET @StartDate = DATEADD(DAY, 1, @StartDate);
END;

SELECT TOP 10 * FROM dimDate;

-----------------------------------------
--  Dimension: Product
-----------------------------------------
CREATE TABLE dimProduct(
    ProductKey INT IDENTITY(1,1)
        CONSTRAINT PK_dimProduct PRIMARY KEY CLUSTERED,
    ProductID INT,
    ProductName VARCHAR(255),
    BrandID INT,
    BrandName VARCHAR(255),
    CategoryID INT,
    CategoryName VARCHAR(255),
    ModelYear INT,
    ListPrice DECIMAL(10,2),
    PriceCategory VARCHAR(20)
);

INSERT INTO dimProduct (ProductID, ProductName, BrandID, BrandName, CategoryID, CategoryName, ModelYear, ListPrice, PriceCategory)
SELECT 
    p.product_id,
    p.product_name,
    p.brand_id,
    b.brand_name,
    p.category_id,
    c.category_name,
    p.model_year,
    p.list_price,
    CASE 
        WHEN p.list_price < 500 THEN 'Budget'
        WHEN p.list_price < 1500 THEN 'Mid-Range'
        WHEN p.list_price < 3000 THEN 'Premium'
        ELSE 'Luxury'
    END AS PriceCategory
FROM ProductsStaging p
    INNER JOIN BrandsStaging b ON p.brand_id = b.brand_id
    INNER JOIN CategoriesStaging c ON p.category_id = c.category_id;

SELECT TOP 10 * FROM dimProduct;

-----------------------------------------
--  Dimension: Customer
-----------------------------------------
CREATE TABLE dimCustomer(
    CustomerKey INT IDENTITY(1,1)
        CONSTRAINT PK_dimCustomer PRIMARY KEY CLUSTERED,
    CustomerID INT,
    FirstName VARCHAR(255),
    LastName VARCHAR(255),
    FullName VARCHAR(510),
    Email VARCHAR(255),
    Phone VARCHAR(25),
    Street VARCHAR(255),
    City VARCHAR(255),
    State VARCHAR(10),
    ZipCode VARCHAR(5),
    Region VARCHAR(20)
);

INSERT INTO dimCustomer (CustomerID, FirstName, LastName, FullName, Email, Phone, Street, City, State, ZipCode, Region)
SELECT 
    customer_id,
    first_name,
    last_name,
    first_name + ' ' + last_name AS FullName,
    email,
    ISNULL(phone, 'No Phone'),
    street,
    city,
    state,
    zip_code,
    CASE 
        WHEN state IN ('CA', 'OR', 'WA', 'NV', 'AZ') THEN 'West'
        WHEN state IN ('TX') THEN 'South'
        WHEN state IN ('NY') THEN 'Northeast'
        ELSE 'Other'
    END AS Region
FROM CustomersStaging;

SELECT TOP 10 * FROM dimCustomer;

-----------------------------------------
--  Dimension: Store
-----------------------------------------
CREATE TABLE dimStore(
    StoreKey INT IDENTITY(1,1)
        CONSTRAINT PK_dimStore PRIMARY KEY CLUSTERED,
    StoreID INT,
    StoreName VARCHAR(255),
    Phone VARCHAR(25),
    Email VARCHAR(255),
    Street VARCHAR(255),
    City VARCHAR(255),
    State VARCHAR(10),
    ZipCode VARCHAR(5),
    Region VARCHAR(20)
);

INSERT INTO dimStore (StoreID, StoreName, Phone, Email, Street, City, State, ZipCode, Region)
SELECT 
    store_id,
    store_name,
    phone,
    email,
    street,
    city,
    state,
    zip_code,
    CASE 
        WHEN state IN ('CA') THEN 'West'
        WHEN state IN ('TX') THEN 'South'
        WHEN state IN ('NY') THEN 'Northeast'
        ELSE 'Other'
    END AS Region
FROM StoresStaging;

SELECT * FROM dimStore;

-----------------------------------------
--  Dimension: Staff
-----------------------------------------
CREATE TABLE dimStaff(
    StaffKey INT IDENTITY(1,1)
        CONSTRAINT PK_dimStaff PRIMARY KEY CLUSTERED,
    StaffID INT,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    FullName VARCHAR(100),
    Email VARCHAR(255),
    Phone VARCHAR(25),
    Active TINYINT,
    ActiveStatus VARCHAR(10),
    StoreID INT,
    ManagerID INT,
    IsManager BIT
);

INSERT INTO dimStaff (StaffID, FirstName, LastName, FullName, Email, Phone, Active, ActiveStatus, StoreID, ManagerID, IsManager)
SELECT 
    staff_id,
    first_name,
    last_name,
    first_name + ' ' + last_name AS FullName,
    email,
    phone,
    active,
    CASE WHEN active = 1 THEN 'Active' ELSE 'Inactive' END AS ActiveStatus,
    store_id,
    TRY_CONVERT(INT, manager_id) AS manager_id,
    CASE WHEN manager_id IS NULL OR manager_id = '' THEN 1 ELSE 0 END AS IsManager
FROM StaffsStaging;

SELECT TOP 10 * FROM dimStaff;

-----------------------------------------
--  Fact Table: factSales
--  Measures: Quantity, ListPrice, Discount, SalePrice, LineTotal, Revenue, DiscountAmount
-----------------------------------------
CREATE TABLE factSales(
    SalesFactKey INT IDENTITY(1,1)
        CONSTRAINT PK_factSales PRIMARY KEY CLUSTERED,
    OrderID INT NOT NULL,
    ItemID INT NOT NULL,
    DateKey INT NOT NULL,
    ProductKey INT NOT NULL,
    CustomerKey INT NOT NULL,
    StoreKey INT NOT NULL,
    StaffKey INT NOT NULL,
    OrderStatus TINYINT,
    Quantity INT,
    ListPrice DECIMAL(10,2),
    Discount DECIMAL(4,2),
    SalePrice DECIMAL(10,2),
    LineTotal DECIMAL(12,2),
    Revenue DECIMAL(12,2),
    DiscountAmount DECIMAL(12,2),
    DaysToShip INT,
    IsOnTime BIT,
    CONSTRAINT FK_factSales_dimDate
        FOREIGN KEY (DateKey) REFERENCES dimDate(DateKey),
    CONSTRAINT FK_factSales_dimProduct
        FOREIGN KEY (ProductKey) REFERENCES dimProduct(ProductKey),
    CONSTRAINT FK_factSales_dimCustomer
        FOREIGN KEY (CustomerKey) REFERENCES dimCustomer(CustomerKey),
    CONSTRAINT FK_factSales_dimStore
        FOREIGN KEY (StoreKey) REFERENCES dimStore(StoreKey),
    CONSTRAINT FK_factSales_dimStaff
        FOREIGN KEY (StaffKey) REFERENCES dimStaff(StaffKey)
);

-----------------------------------------
--  Load factSales
-----------------------------------------
INSERT INTO factSales (OrderID, ItemID, DateKey, ProductKey, CustomerKey, StoreKey, StaffKey, 
                       OrderStatus, Quantity, ListPrice, Discount, SalePrice, LineTotal, 
                       Revenue, DiscountAmount, DaysToShip, IsOnTime)
SELECT 
    oi.order_id,
    oi.item_id,
    d.DateKey,
    p.ProductKey,
    c.CustomerKey,
    s.StoreKey,
    st.StaffKey,
    o.order_status,
    oi.quantity,
    oi.list_price,
    oi.discount,
    oi.sale_price,
    oi.line_total,
    oi.line_total AS Revenue,
    oi.quantity * oi.list_price * oi.discount AS DiscountAmount,
    o.days_to_ship,
    o.is_on_time
FROM OrderItemsClean oi
    INNER JOIN OrdersClean o ON oi.order_id = o.order_id
    INNER JOIN dimDate d ON o.order_date = d.Date
    INNER JOIN dimProduct p ON oi.product_id = p.ProductID
    INNER JOIN dimCustomer c ON o.customer_id = c.CustomerID
    INNER JOIN dimStore s ON o.store_id = s.StoreID
    INNER JOIN dimStaff st ON o.staff_id = st.StaffID;

-- Verification queries
SELECT COUNT(*) AS FactRowCount FROM factSales;

SELECT TOP 10 * FROM factSales;

-----------------------------------------
--  Business Intelligence Queries
-----------------------------------------

-- 1. Sales by Product Category
SELECT 
    p.CategoryName,
    COUNT(DISTINCT f.OrderID) AS TotalOrders,
    SUM(f.Quantity) AS TotalUnitsSold,
    SUM(f.Revenue) AS TotalRevenue,
    AVG(f.SalePrice) AS AvgSalePrice
FROM factSales f
    INNER JOIN dimProduct p ON f.ProductKey = p.ProductKey
GROUP BY p.CategoryName
ORDER BY TotalRevenue DESC;

-- 2. Sales by Store
SELECT 
    s.StoreName,
    s.City,
    s.State,
    COUNT(DISTINCT f.OrderID) AS TotalOrders,
    SUM(f.Revenue) AS TotalRevenue,
    SUM(f.DiscountAmount) AS TotalDiscounts
FROM factSales f
    INNER JOIN dimStore s ON f.StoreKey = s.StoreKey
GROUP BY s.StoreName, s.City, s.State
ORDER BY TotalRevenue DESC;

-- 3. Top Performing Staff
SELECT 
    st.FullName,
    st.ActiveStatus,
    COUNT(DISTINCT f.OrderID) AS TotalOrders,
    SUM(f.Revenue) AS TotalRevenue,
    AVG(f.Revenue) AS AvgOrderValue
FROM factSales f
    INNER JOIN dimStaff st ON f.StaffKey = st.StaffKey
GROUP BY st.FullName, st.ActiveStatus
ORDER BY TotalRevenue DESC;

-- 4. Monthly Sales Trend
SELECT 
    d.Year,
    d.MonthName,
    COUNT(DISTINCT f.OrderID) AS TotalOrders,
    SUM(f.Revenue) AS TotalRevenue,
    AVG(f.Revenue) AS AvgOrderValue
FROM factSales f
    INNER JOIN dimDate d ON f.DateKey = d.DateKey
GROUP BY d.Year, d.Month, d.MonthName
ORDER BY d.Year, d.Month;

-- 5. Customer Analysis
SELECT 
    c.State,
    c.Region,
    COUNT(DISTINCT c.CustomerKey) AS TotalCustomers,
    COUNT(DISTINCT f.OrderID) AS TotalOrders,
    SUM(f.Revenue) AS TotalRevenue,
    AVG(f.Revenue) AS AvgOrderValue
FROM factSales f
    INNER JOIN dimCustomer c ON f.CustomerKey = c.CustomerKey
GROUP BY c.State, c.Region
ORDER BY TotalRevenue DESC;

-- 6. Complete Detailed View
SELECT 
    f.SalesFactKey,
    d.Date AS OrderDate,
    d.Year,
    d.MonthName,
    p.ProductName,
    p.BrandName,
    p.CategoryName,
    p.PriceCategory,
    c.FullName AS CustomerName,
    c.City AS CustomerCity,
    c.State AS CustomerState,
    s.StoreName,
    st.FullName AS StaffName,
    f.Quantity,
    f.ListPrice,
    f.Discount,
    f.SalePrice,
    f.Revenue,
    f.DiscountAmount,
    f.DaysToShip,
    f.IsOnTime
FROM factSales f
    INNER JOIN dimDate d ON f.DateKey = d.DateKey
    INNER JOIN dimProduct p ON f.ProductKey = p.ProductKey
    INNER JOIN dimCustomer c ON f.CustomerKey = c.CustomerKey
    INNER JOIN dimStore s ON f.StoreKey = s.StoreKey
    INNER JOIN dimStaff st ON f.StaffKey = st.StaffKey
ORDER BY d.Date DESC;



--- Analysing the sudden spike in April 2018

-----------------------------------------
-- APRIL 2018 SPIKE ANALYSIS
-- Investigating the dramatic revenue spike
-----------------------------------------

USE BikeStore
GO

-----------------------------------------
-- 1. Monthly Revenue Comparison
-----------------------------------------
SELECT 
    d.Year,
    d.Month,
    d.MonthName,
    COUNT(DISTINCT f.OrderID) AS TotalOrders,
    COUNT(*) AS TotalLineItems,
    SUM(f.Quantity) AS TotalUnits,
    SUM(f.Revenue) AS TotalRevenue,
    AVG(f.Revenue) AS AvgLineRevenue,
    MIN(d.Date) AS FirstOrderDate,
    MAX(d.Date) AS LastOrderDate,
    DATEDIFF(DAY, MIN(d.Date), MAX(d.Date)) + 1 AS DaysWithOrders
FROM factSales f
    INNER JOIN dimDate d ON f.DateKey = d.DateKey
WHERE d.Year IN (2016, 2017, 2018)
GROUP BY d.Year, d.Month, d.MonthName
ORDER BY d.Year, d.Month;

-----------------------------------------
-- 2. Focus on April Across All Years
-----------------------------------------
SELECT 
    d.Year,
    'April' AS Month,
    COUNT(DISTINCT f.OrderID) AS Orders,
    SUM(f.Revenue) AS Revenue,
    AVG(f.Revenue) AS AvgOrderValue,
    SUM(f.Quantity) AS Units,
    -- Calculate percentage difference from previous year
    SUM(f.Revenue) - LAG(SUM(f.Revenue)) OVER (ORDER BY d.Year) AS RevenueDiff,
    CAST(((SUM(f.Revenue) - LAG(SUM(f.Revenue)) OVER (ORDER BY d.Year)) / 
          NULLIF(LAG(SUM(f.Revenue)) OVER (ORDER BY d.Year), 0) * 100) AS DECIMAL(10,2)) AS PercentChange
FROM factSales f
    INNER JOIN dimDate d ON f.DateKey = d.DateKey
WHERE d.Month = 4
GROUP BY d.Year
ORDER BY d.Year;

-----------------------------------------
-- 3. Detailed April 2018 Analysis
-----------------------------------------
SELECT 
    f.OrderID,
    d.Date,
    c.FullName AS Customer,
    c.State AS CustomerState,
    s.StoreName,
    st.FullName AS Staff,
    COUNT(*) AS LineItems,
    SUM(f.Quantity) AS TotalUnits,
    SUM(f.Revenue) AS OrderRevenue,
    AVG(f.Discount) AS AvgDiscount
FROM factSales f
    INNER JOIN dimDate d ON f.DateKey = d.DateKey
    INNER JOIN dimCustomer c ON f.CustomerKey = c.CustomerKey
    INNER JOIN dimStore s ON f.StoreKey = s.StoreKey
    INNER JOIN dimStaff st ON f.StaffKey = st.StaffKey
WHERE d.Year = 2018 AND d.Month = 4
GROUP BY f.OrderID, d.Date, c.FullName, c.State, s.StoreName, st.FullName
ORDER BY OrderRevenue DESC;

-----------------------------------------
-- 4. Check for Duplicate Orders
-----------------------------------------
SELECT 
    f.OrderID,
    f.ItemID,
    COUNT(*) AS Occurrences,
    SUM(f.Revenue) AS TotalRevenue
FROM factSales f
    INNER JOIN dimDate d ON f.DateKey = d.DateKey
WHERE d.Year = 2018 AND d.Month = 4
GROUP BY f.OrderID, f.ItemID
HAVING COUNT(*) > 1
ORDER BY Occurrences DESC;

-----------------------------------------
-- 5. Product Analysis for April 2018
-----------------------------------------
SELECT TOP 20
    p.ProductName,
    p.CategoryName,
    p.BrandName,
    COUNT(DISTINCT f.OrderID) AS OrdersContainingProduct,
    SUM(f.Quantity) AS TotalUnits,
    SUM(f.Revenue) AS TotalRevenue,
    AVG(f.SalePrice) AS AvgSalePrice,
    AVG(f.Discount) AS AvgDiscount
FROM factSales f
    INNER JOIN dimDate d ON f.DateKey = d.DateKey
    INNER JOIN dimProduct p ON f.ProductKey = p.ProductKey
WHERE d.Year = 2018 AND d.Month = 4
GROUP BY p.ProductName, p.CategoryName, p.BrandName
ORDER BY TotalRevenue DESC;

-----------------------------------------
-- 6. Abnormal Quantity Check
-----------------------------------------
SELECT 
    f.OrderID,
    f.ItemID,
    d.Date,
    p.ProductName,
    p.CategoryName,
    f.Quantity,
    f.ListPrice,
    f.SalePrice,
    f.Revenue,
    c.FullName AS Customer
FROM factSales f
    INNER JOIN dimDate d ON f.DateKey = d.DateKey
    INNER JOIN dimProduct p ON f.ProductKey = p.ProductKey
    INNER JOIN dimCustomer c ON f.CustomerKey = c.CustomerKey
WHERE d.Year = 2018 AND d.Month = 4
    AND (f.Quantity > 5 OR f.Revenue > 20000)  -- Flag unusual transactions
ORDER BY f.Quantity DESC, f.Revenue DESC;

-----------------------------------------
-- 7. Daily Revenue Distribution in April 2018
-----------------------------------------
SELECT 
    d.Date,
    d.DayName,
    COUNT(DISTINCT f.OrderID) AS Orders,
    SUM(f.Revenue) AS DailyRevenue,
    AVG(f.Revenue) AS AvgLineRevenue
FROM factSales f
    INNER JOIN dimDate d ON f.DateKey = d.DateKey
WHERE d.Year = 2018 AND d.Month = 4
GROUP BY d.Date, d.DayName
ORDER BY d.Date;

-----------------------------------------
-- 8. Compare Order Patterns: April 2017 vs April 2018
-----------------------------------------
SELECT 
    'April 2017' AS Period,
    COUNT(DISTINCT f.OrderID) AS TotalOrders,
    COUNT(*) AS TotalLineItems,
    SUM(f.Revenue) AS TotalRevenue,
    AVG(f.Revenue) AS AvgLineRevenue,
    MAX(f.Revenue) AS MaxLineRevenue,
    SUM(f.Quantity) AS TotalQuantity
FROM factSales f
    INNER JOIN dimDate d ON f.DateKey = d.DateKey
WHERE d.Year = 2017 AND d.Month = 4

UNION ALL

SELECT 
    'April 2018' AS Period,
    COUNT(DISTINCT f.OrderID) AS TotalOrders,
    COUNT(*) AS TotalLineItems,
    SUM(f.Revenue) AS TotalRevenue,
    AVG(f.Revenue) AS AvgLineRevenue,
    MAX(f.Revenue) AS MaxLineRevenue,
    SUM(f.Quantity) AS TotalQuantity
FROM factSales f
    INNER JOIN dimDate d ON f.DateKey = d.DateKey
WHERE d.Year = 2018 AND d.Month = 4;

-----------------------------------------
-- 9. Customer Behavior in April 2018
-----------------------------------------
SELECT 
    c.CustomerID,
    c.FullName,
    c.State,
    COUNT(DISTINCT f.OrderID) AS OrdersInApril2018,
    SUM(f.Revenue) AS TotalSpent,
    AVG(f.Revenue) AS AvgLineValue,
    -- Compare to their historical behavior
    (SELECT COUNT(DISTINCT f2.OrderID) 
     FROM factSales f2 
     WHERE f2.CustomerKey = f.CustomerKey) AS TotalHistoricalOrders,
    (SELECT SUM(f2.Revenue) 
     FROM factSales f2 
     WHERE f2.CustomerKey = f.CustomerKey) AS TotalHistoricalRevenue
FROM factSales f
    INNER JOIN dimDate d ON f.DateKey = d.DateKey
    INNER JOIN dimCustomer c ON f.CustomerKey = c.CustomerKey
WHERE d.Year = 2018 AND d.Month = 4
GROUP BY c.CustomerID, c.FullName, c.State, f.CustomerKey
ORDER BY TotalSpent DESC;

-----------------------------------------
-- 10. Data Completeness Check
-----------------------------------------
SELECT 
    d.Year,
    d.Month,
    d.MonthName,
    COUNT(DISTINCT d.Date) AS DaysInMonth,
    COUNT(DISTINCT f.OrderID) AS OrdersPlaced,
    CASE 
        WHEN COUNT(DISTINCT d.Date) < 28 THEN 'INCOMPLETE MONTH'
        WHEN COUNT(DISTINCT f.OrderID) = 0 THEN 'NO ORDERS'
        ELSE 'COMPLETE'
    END AS DataStatus
FROM dimDate d
    LEFT JOIN factSales f ON d.DateKey = f.DateKey
WHERE d.Year = 2018
GROUP BY d.Year, d.Month, d.MonthName
ORDER BY d.Month;

-----------------------------------------
-- 11. Post-April 2018 Analysis
-----------------------------------------
SELECT 
    d.Year,
    d.Month,
    d.MonthName,
    COUNT(DISTINCT f.OrderID) AS Orders,
    ISNULL(SUM(f.Revenue), 0) AS Revenue
FROM dimDate d
    LEFT JOIN factSales f ON d.DateKey = f.DateKey
WHERE d.Date >= '2018-05-01' AND d.Date <= '2018-12-31'
GROUP BY d.Year, d.Month, d.MonthName
ORDER BY d.Month;

-----------------------------------------
-- 12. Statistical Outlier Detection
-----------------------------------------
WITH MonthlyStats AS (
    SELECT 
        AVG(MonthlyRevenue) AS AvgRevenue,
        STDEV(MonthlyRevenue) AS StdDevRevenue
    FROM (
        SELECT SUM(f.Revenue) AS MonthlyRevenue
        FROM factSales f
            INNER JOIN dimDate d ON f.DateKey = d.DateKey
        GROUP BY d.Year, d.Month
    ) AS Months
),
MonthlyData AS (
    SELECT 
        d.Year,
        d.Month,
        SUM(f.Revenue) AS MonthlyRevenue
    FROM factSales f
        INNER JOIN dimDate d ON f.DateKey = d.DateKey
    GROUP BY d.Year, d.Month
)
SELECT 
    md.Year,
    md.Month,
    md.MonthlyRevenue,
    ms.AvgRevenue,
    ms.StdDevRevenue,
    (md.MonthlyRevenue - ms.AvgRevenue) / NULLIF(ms.StdDevRevenue, 0) AS ZScore,
    CASE 
        WHEN ABS((md.MonthlyRevenue - ms.AvgRevenue) / NULLIF(ms.StdDevRevenue, 0)) > 3 
        THEN 'EXTREME OUTLIER (>3 SD)'
        WHEN ABS((md.MonthlyRevenue - ms.AvgRevenue) / NULLIF(ms.StdDevRevenue, 0)) > 2 
        THEN 'OUTLIER (>2 SD)'
        ELSE 'NORMAL'
    END AS OutlierStatus
FROM MonthlyData md
CROSS JOIN MonthlyStats ms
ORDER BY md.Year, md.Month;