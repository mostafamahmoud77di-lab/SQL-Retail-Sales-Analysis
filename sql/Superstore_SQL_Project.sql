-- Mini-Project 5: Retail Sales Analysis
-- Name: Mostafa Mahmoud
-- Tool: SQL Server

USE SuperstoreDB;
GO

-- 1. Clean NULL values in staging table
UPDATE dbo.[Central data]
SET Sales = 0
WHERE Sales IS NULL;
GO

-- 2. Drop tables if they already exist
IF OBJECT_ID('dbo.FactSales')     IS NOT NULL DROP TABLE dbo.FactSales;
IF OBJECT_ID('dbo.Orders')        IS NOT NULL DROP TABLE dbo.Orders;
IF OBJECT_ID('dbo.Products')      IS NOT NULL DROP TABLE dbo.Products;
IF OBJECT_ID('dbo.Customers')     IS NOT NULL DROP TABLE dbo.Customers;
IF OBJECT_ID('dbo.Locations')     IS NOT NULL DROP TABLE dbo.Locations;
IF OBJECT_ID('dbo.SubCategories') IS NOT NULL DROP TABLE dbo.SubCategories;
IF OBJECT_ID('dbo.Categories')    IS NOT NULL DROP TABLE dbo.Categories;
IF OBJECT_ID('dbo.States')        IS NOT NULL DROP TABLE dbo.States;
IF OBJECT_ID('dbo.ShipModes')     IS NOT NULL DROP TABLE dbo.ShipModes;
IF OBJECT_ID('dbo.Segments')      IS NOT NULL DROP TABLE dbo.Segments;
GO

-- 3. Create Normalized Tables (Primary Keys & Foreign Keys)
CREATE TABLE dbo.Segments (
    SegmentID   INT IDENTITY(1,1) PRIMARY KEY,
    SegmentName VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE dbo.ShipModes (
    ShipModeID   INT IDENTITY(1,1) PRIMARY KEY,
    ShipModeName VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE dbo.Categories (
    CategoryID   INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE dbo.SubCategories (
    SubCategoryID   INT IDENTITY(1,1) PRIMARY KEY,
    SubCategoryName VARCHAR(30) NOT NULL UNIQUE,
    CategoryID      INT NOT NULL FOREIGN KEY REFERENCES dbo.Categories(CategoryID)
);

CREATE TABLE dbo.States (
    StateID   INT IDENTITY(1,1) PRIMARY KEY,
    StateName VARCHAR(30) NOT NULL UNIQUE,
    Country   VARCHAR(30) NOT NULL,
    Region    VARCHAR(20) NOT NULL
);

CREATE TABLE dbo.Locations (
    PostalCode INT PRIMARY KEY,
    City       VARCHAR(50) NOT NULL,
    StateID    INT NOT NULL FOREIGN KEY REFERENCES dbo.States(StateID)
);

CREATE TABLE dbo.Customers (
    CustomerID   VARCHAR(10) PRIMARY KEY,
    CustomerName VARCHAR(60) NOT NULL,
    SegmentID    INT NOT NULL FOREIGN KEY REFERENCES dbo.Segments(SegmentID)
);

CREATE TABLE dbo.Products (
    ProductKey    INT IDENTITY(1,1) PRIMARY KEY,
    ProductID     VARCHAR(20) NOT NULL,
    ProductName   VARCHAR(200) NOT NULL,
    SubCategoryID INT NOT NULL FOREIGN KEY REFERENCES dbo.SubCategories(SubCategoryID)
);

CREATE TABLE dbo.Orders (
    OrderID    VARCHAR(20) PRIMARY KEY,
    OrderDate  DATE NOT NULL,
    ShipDate   DATE NOT NULL,
    ShipModeID INT NOT NULL FOREIGN KEY REFERENCES dbo.ShipModes(ShipModeID),
    CustomerID VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES dbo.Customers(CustomerID),
    PostalCode INT NOT NULL FOREIGN KEY REFERENCES dbo.Locations(PostalCode)
);

CREATE TABLE dbo.FactSales (
    RowID      INT PRIMARY KEY,
    OrderID    VARCHAR(20) NOT NULL FOREIGN KEY REFERENCES dbo.Orders(OrderID),
    ProductKey INT NOT NULL FOREIGN KEY REFERENCES dbo.Products(ProductKey),
    Sales      DECIMAL(12,2) NOT NULL,
    Quantity   INT NOT NULL,
    Discount   DECIMAL(4,2) NOT NULL,
    Profit     DECIMAL(12,2) NOT NULL
);
GO

-- 4. Insert Data into Dimension & Fact Tables
INSERT INTO dbo.Segments (SegmentName)
SELECT DISTINCT [Segment] FROM dbo.[Central data] WHERE [Segment] IS NOT NULL;

INSERT INTO dbo.ShipModes (ShipModeName)
SELECT DISTINCT [Ship_Mode] FROM dbo.[Central data] WHERE [Ship_Mode] IS NOT NULL;

INSERT INTO dbo.Categories (CategoryName)
SELECT DISTINCT [Category] FROM dbo.[Central data] WHERE [Category] IS NOT NULL;

INSERT INTO dbo.States (StateName, Country, Region)
SELECT DISTINCT [State], [Country], [Region] FROM dbo.[Central data] WHERE [State] IS NOT NULL;

INSERT INTO dbo.SubCategories (SubCategoryName, CategoryID)
SELECT DISTINCT s.[Sub_Category], c.CategoryID
FROM dbo.[Central data] s
JOIN dbo.Categories c ON c.CategoryName = s.[Category];

INSERT INTO dbo.Customers (CustomerID, CustomerName, SegmentID)
SELECT DISTINCT s.[Customer_ID], s.[Customer_Name], sg.SegmentID
FROM dbo.[Central data] s
JOIN dbo.Segments sg ON sg.SegmentName = s.[Segment];

INSERT INTO dbo.Locations (PostalCode, City, StateID)
SELECT DISTINCT CAST(s.[Postal_Code] AS INT), s.[City], st.StateID
FROM dbo.[Central data] s
JOIN dbo.States st ON st.StateName = s.[State];

INSERT INTO dbo.Products (ProductID, ProductName, SubCategoryID)
SELECT DISTINCT s.[Product_ID], s.[Product_Name], sc.SubCategoryID
FROM dbo.[Central data] s
JOIN dbo.SubCategories sc ON sc.SubCategoryName = s.[Sub_Category];

INSERT INTO dbo.Orders (OrderID, OrderDate, ShipDate, ShipModeID, CustomerID, PostalCode)
SELECT DISTINCT s.[Order_ID], CAST(s.[Order_Date] AS DATE), CAST(s.[Ship_Date] AS DATE),
       sm.ShipModeID, s.[Customer_ID], CAST(s.[Postal_Code] AS INT)
FROM dbo.[Central data] s
JOIN dbo.ShipModes sm ON sm.ShipModeName = s.[Ship_Mode];

INSERT INTO dbo.FactSales (RowID, OrderID, ProductKey, Sales, Quantity, Discount, Profit)
SELECT CAST(s.[Row_ID] AS INT), s.[Order_ID], p.ProductKey,
       CAST(s.[Sales] AS DECIMAL(12,2)), CAST(s.[Quantity] AS INT),
       CAST(s.[Discount] AS DECIMAL(4,2)), CAST(s.[Profit] AS DECIMAL(12,2))
FROM dbo.[Central data] s
JOIN dbo.Products p ON p.ProductID = s.[Product_ID] AND p.ProductName = s.[Product_Name];
GO

-- 5. Data Validation Check
SELECT 
    (SELECT COUNT(*) FROM dbo.[Central data]) AS Staging_Rows,
    (SELECT COUNT(*) FROM dbo.FactSales) AS Fact_Rows,
    ROUND((SELECT SUM(Sales) FROM dbo.FactSales), 2) AS Total_Sales,
    ROUND((SELECT SUM(Profit) FROM dbo.FactSales), 2) AS Total_Profit;
GO

-- ANALYTICAL QUERIES

-- Query 1: Overall Company KPIs
SELECT 
    COUNT(DISTINCT f.OrderID) AS Total_Orders,
    COUNT(DISTINCT o.CustomerID) AS Total_Customers,
    SUM(f.Quantity) AS Total_Units_Sold,
    ROUND(SUM(f.Sales), 2) AS Total_Sales,
    ROUND(SUM(f.Profit), 2) AS Total_Profit,
    ROUND(AVG(f.Profit), 2) AS Avg_Profit,
    ROUND(MAX(f.Sales), 2) AS Max_Sale,
    ROUND(AVG(f.Discount) * 100, 2) AS Avg_Discount_Pct
FROM dbo.FactSales f
JOIN dbo.Orders o ON o.OrderID = f.OrderID;
GO

-- Query 2: Sales and Profit by State (JOIN)
SELECT 
    st.StateName,
    COUNT(DISTINCT f.OrderID) AS Total_Orders,
    ROUND(SUM(f.Sales), 2) AS Total_Sales,
    ROUND(SUM(f.Profit), 2) AS Total_Profit,
    ROUND(AVG(f.Discount) * 100, 2) AS Avg_Discount_Pct
FROM dbo.FactSales f
JOIN dbo.Orders o ON o.OrderID = f.OrderID
JOIN dbo.Locations l ON l.PostalCode = o.PostalCode
JOIN dbo.States st ON st.StateID = l.StateID
GROUP BY st.StateName
ORDER BY Total_Sales DESC;
GO

-- Query 3: States Generating Losses (HAVING)
SELECT 
    st.StateName,
    ROUND(SUM(f.Sales), 2) AS Total_Sales,
    ROUND(SUM(f.Profit), 2) AS Total_Profit,
    ROUND(AVG(f.Discount) * 100, 2) AS Avg_Discount_Pct
FROM dbo.FactSales f
JOIN dbo.Orders o ON o.OrderID = f.OrderID
JOIN dbo.Locations l ON l.PostalCode = o.PostalCode
JOIN dbo.States st ON st.StateID = l.StateID
GROUP BY st.StateName
HAVING SUM(f.Profit) < 0
ORDER BY Total_Profit ASC;
GO

-- Query 4: Top 10 Most Profitable Cities
SELECT TOP 10 
    l.City, 
    st.StateName,
    ROUND(SUM(f.Sales), 2) AS Total_Sales,
    ROUND(SUM(f.Profit), 2) AS Total_Profit
FROM dbo.FactSales f
JOIN dbo.Orders o ON o.OrderID = f.OrderID
JOIN dbo.Locations l ON l.PostalCode = o.PostalCode
JOIN dbo.States st ON st.StateID = l.StateID
GROUP BY l.City, st.StateName
ORDER BY Total_Profit DESC;
GO

-- Query 5: Customer Segment Performance
SELECT 
    sg.SegmentName,
    COUNT(DISTINCT o.CustomerID) AS Customers,
    COUNT(DISTINCT f.OrderID) AS Orders,
    ROUND(SUM(f.Sales), 2) AS Total_Sales,
    ROUND(SUM(f.Profit), 2) AS Total_Profit,
    ROUND((SUM(f.Profit) / SUM(f.Sales)) * 100, 2) AS Profit_Margin_Pct
FROM dbo.FactSales f
JOIN dbo.Orders o ON o.OrderID = f.OrderID
JOIN dbo.Customers c ON c.CustomerID = o.CustomerID
JOIN dbo.Segments sg ON sg.SegmentID = c.SegmentID
GROUP BY sg.SegmentName
ORDER BY Total_Sales DESC;
GO

-- Query 6: Monthly Sales Trends
SELECT 
    YEAR(o.OrderDate) AS Order_Year,
    MONTH(o.OrderDate) AS Order_Month,
    ROUND(SUM(f.Sales), 2) AS Monthly_Sales,
    ROUND(SUM(f.Profit), 2) AS Monthly_Profit
FROM dbo.FactSales f
JOIN dbo.Orders o ON o.OrderID = f.OrderID
GROUP BY YEAR(o.OrderDate), MONTH(o.OrderDate)
ORDER BY Order_Year, Order_Month;
GO

-- Query 7: Average Profit and Discount by Product Category (JOIN)
SELECT 
    c.CategoryName,
    COUNT(*) AS Order_Lines,
    ROUND(SUM(f.Sales), 2) AS Total_Sales,
    ROUND(SUM(f.Profit), 2) AS Total_Profit,
    ROUND(AVG(f.Profit), 2) AS Avg_Profit,
    ROUND(AVG(f.Discount) * 100, 2) AS Avg_Discount_Pct
FROM dbo.FactSales f
JOIN dbo.Products p ON p.ProductKey = f.ProductKey
JOIN dbo.SubCategories sc ON sc.SubCategoryID = p.SubCategoryID
JOIN dbo.Categories c ON c.CategoryID = sc.CategoryID
GROUP BY c.CategoryName
ORDER BY Total_Profit DESC;
GO

-- Query 8: Sub-Category Profitability Breakdown
SELECT 
    c.CategoryName,
    sc.SubCategoryName,
    ROUND(SUM(f.Sales), 2) AS Total_Sales,
    ROUND(SUM(f.Profit), 2) AS Total_Profit,
    ROUND(AVG(f.Discount) * 100, 2) AS Avg_Discount_Pct
FROM dbo.FactSales f
JOIN dbo.Products p ON p.ProductKey = f.ProductKey
JOIN dbo.SubCategories sc ON sc.SubCategoryID = p.SubCategoryID
JOIN dbo.Categories c ON c.CategoryID = sc.CategoryID
GROUP BY c.CategoryName, sc.SubCategoryName
ORDER BY Total_Profit DESC;
GO

-- Query 9: Shipping Performance by Ship Mode
SELECT 
    sm.ShipModeName,
    COUNT(*) AS Total_Orders,
    ROUND(AVG(CAST(DATEDIFF(DAY, o.OrderDate, o.ShipDate) AS FLOAT)), 2) AS Avg_Shipping_Days
FROM dbo.Orders o
JOIN dbo.ShipModes sm ON sm.ShipModeID = o.ShipModeID
GROUP BY sm.ShipModeName
ORDER BY Avg_Shipping_Days;
GO

-- Query 10: Classify Products by Profit using CASE Statement
SELECT 
    Profit_Category,
    COUNT(*) AS Number_of_Products,
    ROUND(SUM(Total_Sales), 2) AS Total_Sales,
    ROUND(SUM(Total_Profit), 2) AS Total_Profit
FROM (
    SELECT 
        p.ProductKey,
        SUM(f.Sales) AS Total_Sales,
        SUM(f.Profit) AS Total_Profit,
        CASE 
            WHEN SUM(f.Profit) >= 100 THEN 'High Profit'
            WHEN SUM(f.Profit) >= 0 THEN 'Medium Profit'
            ELSE 'Low Profit / Loss'
        END AS Profit_Category
    FROM dbo.FactSales f
    JOIN dbo.Products p ON p.ProductKey = f.ProductKey
    GROUP BY p.ProductKey
) t
GROUP BY Profit_Category
ORDER BY Total_Profit DESC;
GO

-- Query 11: Impact of Discount Levels on Profit using CASE Statement
SELECT 
    CASE 
        WHEN Discount = 0 THEN 'No Discount (0%)'
        WHEN Discount <= 0.20 THEN 'Low Discount (1% - 20%)'
        WHEN Discount <= 0.40 THEN 'Medium Discount (21% - 40%)'
        ELSE 'High Discount (> 40%)'
    END AS Discount_Level,
    COUNT(*) AS Order_Lines,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM dbo.FactSales
GROUP BY 
    CASE 
        WHEN Discount = 0 THEN 'No Discount (0%)'
        WHEN Discount <= 0.20 THEN 'Low Discount (1% - 20%)'
        WHEN Discount <= 0.40 THEN 'Medium Discount (21% - 40%)'
        ELSE 'High Discount (> 40%)'
    END
ORDER BY Total_Profit DESC;
GO

-- Query 12: Products with Profit Higher Than Average (Subquery)
SELECT TOP 15
    p.ProductName,
    ROUND(SUM(f.Sales), 2) AS Total_Sales,
    ROUND(SUM(f.Profit), 2) AS Total_Profit
FROM dbo.FactSales f
JOIN dbo.Products p ON p.ProductKey = f.ProductKey
GROUP BY p.ProductKey, p.ProductName
HAVING SUM(f.Profit) > (
    SELECT AVG(Product_Profit)
    FROM (
        SELECT SUM(Profit) AS Product_Profit
        FROM dbo.FactSales
        GROUP BY ProductKey
    ) avg_table
)
ORDER BY Total_Profit DESC;
GO

-- Query 13: States Performing Below Average Sales (Subquery)
SELECT 
    st.StateName,
    ROUND(SUM(f.Sales), 2) AS Total_Sales,
    ROUND(SUM(f.Profit), 2) AS Total_Profit
FROM dbo.FactSales f
JOIN dbo.Orders o ON o.OrderID = f.OrderID
JOIN dbo.Locations l ON l.PostalCode = o.PostalCode
JOIN dbo.States st ON st.StateID = l.StateID
GROUP BY st.StateName
HAVING SUM(f.Sales) < (
    SELECT AVG(State_Sales)
    FROM (
        SELECT SUM(f2.Sales) AS State_Sales
        FROM dbo.FactSales f2
        JOIN dbo.Orders o2 ON o2.OrderID = f2.OrderID
        JOIN dbo.Locations l2 ON l2.PostalCode = o2.PostalCode
        GROUP BY l2.StateID
    ) avg_states
)
ORDER BY Total_Sales DESC;
GO