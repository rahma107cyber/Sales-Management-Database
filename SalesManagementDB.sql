/*
    Sales Management Database
    SQL Server (T-SQL)
    Fictional sample data for learning and portfolio use.
*/
IF DB_ID(N'SalesManagementDB') IS NULL
    CREATE DATABASE SalesManagementDB;
GO
USE SalesManagementDB;
GO

DROP TABLE IF EXISTS OrderDetails;
DROP TABLE IF EXISTS SalesOrders;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS Categories;
DROP TABLE IF EXISTS Customers;
DROP TABLE IF EXISTS Salespersons;
GO

CREATE TABLE Salespersons (
    SalespersonID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(120) NULL UNIQUE,
    HireDate DATE NOT NULL
);

CREATE TABLE Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Phone NVARCHAR(20) NULL,
    Email NVARCHAR(120) NULL UNIQUE,
    City NVARCHAR(60) NULL
);

CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE Products (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryID INT NOT NULL,
    ProductName NVARCHAR(100) NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL CHECK (UnitPrice >= 0),
    StockQuantity INT NOT NULL DEFAULT 0 CHECK (StockQuantity >= 0),
    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryID)
        REFERENCES Categories(CategoryID)
);

CREATE TABLE SalesOrders (
    SalesOrderID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    SalespersonID INT NOT NULL,
    OrderDate DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    OrderStatus NVARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (OrderStatus IN ('Pending','Processing','Completed','Cancelled')),
    CONSTRAINT FK_SalesOrders_Customers FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID),
    CONSTRAINT FK_SalesOrders_Salespersons FOREIGN KEY (SalespersonID)
        REFERENCES Salespersons(SalespersonID)
);

CREATE TABLE OrderDetails (
    OrderDetailID INT IDENTITY(1,1) PRIMARY KEY,
    SalesOrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    UnitPrice DECIMAL(10,2) NOT NULL CHECK (UnitPrice >= 0),
    CONSTRAINT FK_OrderDetails_SalesOrders FOREIGN KEY (SalesOrderID)
        REFERENCES SalesOrders(SalesOrderID),
    CONSTRAINT FK_OrderDetails_Products FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),
    CONSTRAINT UQ_OrderDetails_Order_Product UNIQUE (SalesOrderID, ProductID)
);
GO

INSERT INTO Salespersons (FullName, Email, HireDate) VALUES
(N'Ahmed Samir',N'ahmed.sales@example.com','2022-04-01'),
(N'Mona Adel',N'mona.sales@example.com','2023-01-15'),
(N'Omar Hany',N'omar.sales@example.com','2021-09-10');

INSERT INTO Customers (FullName, Phone, Email, City) VALUES
(N'Sara Ali',N'01040000001',N'sara.customer@example.com',N'Alexandria'),
(N'Mahmoud Nabil',N'01040000002',N'mahmoud.customer@example.com',N'Cairo'),
(N'Noha Tarek',N'01040000003',N'noha.customer@example.com',N'Giza'),
(N'Youssef Adel',N'01040000004',N'youssef.customer@example.com',N'Alexandria');

INSERT INTO Categories (CategoryName) VALUES
(N'Electronics'),(N'Office Supplies'),(N'Accessories');

INSERT INTO Products (CategoryID, ProductName, UnitPrice, StockQuantity) VALUES
(1,N'Wireless Keyboard',650.00,25),
(1,N'Computer Mouse',320.00,40),
(2,N'Notebook Pack',90.00,100),
(3,N'USB-C Cable',180.00,60),
(3,N'Laptop Stand',450.00,18);

INSERT INTO SalesOrders (CustomerID, SalespersonID, OrderDate, OrderStatus) VALUES
(1,1,'2026-11-20','Completed'),
(2,2,'2026-11-21','Completed'),
(3,1,'2026-11-25','Processing'),
(4,3,'2026-12-01','Pending');

INSERT INTO OrderDetails (SalesOrderID, ProductID, Quantity, UnitPrice) VALUES
(1,1,1,650.00),(1,2,1,320.00),
(2,3,3,90.00),(2,4,2,180.00),
(3,5,1,450.00),(3,2,2,320.00),
(4,1,1,650.00),(4,4,1,180.00);
GO

-- 1. Display order totals.
SELECT so.SalesOrderID, so.OrderDate, so.OrderStatus,
       c.FullName AS CustomerName,
       SUM(od.Quantity * od.UnitPrice) AS OrderTotal
FROM SalesOrders AS so
JOIN Customers AS c ON c.CustomerID = so.CustomerID
JOIN OrderDetails AS od ON od.SalesOrderID = so.SalesOrderID
GROUP BY so.SalesOrderID, so.OrderDate, so.OrderStatus, c.FullName
ORDER BY so.OrderDate;

-- 2. Show detailed sales order lines.
SELECT so.SalesOrderID, p.ProductName, od.Quantity, od.UnitPrice,
       od.Quantity * od.UnitPrice AS LineTotal
FROM OrderDetails AS od
JOIN SalesOrders AS so ON so.SalesOrderID = od.SalesOrderID
JOIN Products AS p ON p.ProductID = od.ProductID
ORDER BY so.SalesOrderID;

-- 3. Sales total by salesperson.
SELECT sp.FullName AS SalespersonName,
       SUM(od.Quantity * od.UnitPrice) AS TotalSales
FROM Salespersons AS sp
JOIN SalesOrders AS so ON so.SalespersonID = sp.SalespersonID
JOIN OrderDetails AS od ON od.SalesOrderID = so.SalesOrderID
WHERE so.OrderStatus <> 'Cancelled'
GROUP BY sp.SalespersonID, sp.FullName
ORDER BY TotalSales DESC;

-- 4. Products with low stock (10 or fewer units).
SELECT ProductName, StockQuantity
FROM Products
WHERE StockQuantity <= 10
ORDER BY StockQuantity;

-- 5. Number of orders by status.
SELECT OrderStatus, COUNT(*) AS OrdersCount
FROM SalesOrders
GROUP BY OrderStatus;

-- 6. Top-selling products by quantity.
SELECT p.ProductName, SUM(od.Quantity) AS UnitsSold
FROM Products AS p
JOIN OrderDetails AS od ON od.ProductID = p.ProductID
JOIN SalesOrders AS so ON so.SalesOrderID = od.SalesOrderID
WHERE so.OrderStatus = 'Completed'
GROUP BY p.ProductID, p.ProductName
ORDER BY UnitsSold DESC;
GO
