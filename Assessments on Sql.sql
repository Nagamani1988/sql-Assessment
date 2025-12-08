
create table 
Customers( 
         CustID INT PRIMARY KEY, 
          CustName VARCHAR(100), 
         Email VARCHAR(200), 
        City VARCHAR(100)
  )
 
 INSERT INTO Customers (CustID, CustName, Email, City) VALUES
(1, 'Amit Sharma', 'amit.sharma@gmail.com', 'Mumbai'),
(2, 'Ravi Kumar', 'ravi.kumar@yahoo.com', 'Delhi'),
(3, 'Priya Singh', 'priya.singh@gmail.com', 'Pune'),
(4, 'John Mathew', 'john.mathew@hotmail.com', 'Bangalore'),
(5, 'Sara Thomas', 'sara.thomas@gmail.com', 'Kochi'),
(6, 'Nidhi Jain', 'nidhi.jain@gmail.com', NULL);
 
 select * from Customers;

 2. create table Products
 (

    ProductID INT PRIMARY KEY, 
    ProductName VARCHAR(100), 
    Price DECIMAL(10,2), 
    Stock INT CHECK(Stock >= 0) 
) 
INSERT INTO Products (ProductID, ProductName, Price, Stock) VALUES
(101, 'Laptop Pro 14', 75000, 15),
(102, 'Laptop Air 13', 55000, 8),
(103, 'Wireless Mouse', 800, 50),
(104, 'Mechanical Keyboard', 3000, 20),
(105, 'USB-C Charger', 1200, 5),
(106, '27-inch Monitor', 18000, 10),
(107, 'Pen Drive 64GB', 600, 80);

select * from Products;

3.  
create table orders
(
    OrderID INT PRIMARY KEY, 
    CustID INT FOREIGN KEY REFERENCES Customers(CustID), 
    OrderDate DATE, 
    Status VARCHAR(20) 
)
INSERT INTO Orders (OrderID, CustID, OrderDate, Status) VALUES
(5001, 1, '2025-01-05', 'Pending'),
(5002, 2, '2025-01-10', 'Completed'),
(5003, 1, '2025-01-20', 'Completed'),
(5004, 3, '2025-02-01', 'Pending'),
(5005, 4, '2025-02-15', 'Completed'),
(5006, 5, '2025-02-18', 'Pending');
select * from Orders;

4.  
 create table OrderDetails( 
    DetailID INT PRIMARY KEY, 
    OrderID INT FOREIGN KEY REFERENCES Orders(OrderID), 
    ProductID INT FOREIGN KEY REFERENCES Products(ProductID), 
    Qty INT CHECK(Qty > 0)
    )
    INSERT INTO OrderDetails (DetailID, OrderID, ProductID, Qty) VALUES
(9001, 5001, 101, 1),
(9002, 5001, 103, 2),
 
(9003, 5002, 104, 1),
(9004, 5002, 103, 1),
 
(9005, 5003, 102, 1),
(9006, 5003, 105, 1),
(9007, 5003, 103, 3),
 
(9008, 5004, 106, 1),
 
(9009, 5005, 107, 4),
(9010, 5005, 104, 1),
 
(9011, 5006, 101, 1),
(9012, 5006, 107, 2);
 select * from OrderDetails;
 
 5.  
create table Payments( 
    PaymentID INT PRIMARY KEY, 
    OrderID INT FOREIGN KEY REFERENCES Orders(OrderID), 
    Amount DECIMAL(10,2), 
    PaymentDate DATE
    )
    INSERT INTO Payments (PaymentID, OrderID, Amount, PaymentDate) VALUES
(7001, 5002, 3300, '2025-01-11'),
(7002, 5003, 62000, '2025-01-22'),
(7003, 5005, 4500, '2025-02-16');
select * from Payments;

----SQL QUERIES---
---Q1. List customers who placed an order in the last 30 days. (USE JOINS)
Select * from Customers;
Select c.CustID, c.CustName, c.Email, c.City
From Customers c
JOIN Orders o 
    ON c.CustID = o.CustID
Where o.OrderDate >= DATEADD(DAY, -30, GETDATE());

---Q2. Display top 3 products that generated the highest total sales amount. 
--(Use aggregate + joins)

Select Top 3 
    p.ProductID,
    p.ProductName,
    Sum(od.Quantity * od.UnitPrice) AS TotalSalesAmount
From Products p
JOIN OrderDetails od 
    ON p.ProductID = od.ProductID
Group By p.ProductID, p.ProductName
Order By TotalSalesAmount Desc;
select * from Products;

---Q3. For each city, show number of customers and total order count
select * from Customers;
select * from Orders;
Select 
    c.City,
    Count(Distinct c.CustID) As NumberOfCustomers,
    Count(o.OrderID) AS TotalOrderCount
From Customers c
LEFT JOIN Orders o 
    ON c.CustID = o.CustID
Group By c.City;

---Q4. Retrieve orders that contain more than 2 different products.
select * from Products;
select * from orders;

Select  OrderID
From OrderDetails
Group By OrderID
Having Count(Distinct ProductID) > 2;

----Q5. Show orders where total payable amount is greater than 10,000. 
---(Hint: SUM(Qty * Price))

select * from Products;

----Q6. List customers who ordered the same product more than once. 
select * from Customers;
select * from Orders;
Select
    c.CustID,
    c.CustName,
    od.ProductID
From Customers As c
JOIN Orders AS o
    ON o.CustID = c.CustID
JOIN OrderDetails AS od
    ON od.OrderID = o.OrderID
Group By c.CustID, c.CustName, od.ProductID
Having Count(Distinct o.OrderID) > 1;

-----Q7. Display employee-wise order processing details 
----(Assume Orders table has EmployeeID column)
select * from Orders;

Select EmployeeID, Count(OrderID) AS TotalOrders, Sum(OrderAmount) AS TotalAmount
From Orders
Group BY EmployeeID
Orders

---1. Create a view vw_LowStockProducts 
--Show only products with stock < 5. 
--View should be WITH SCHEMABINDING and Encrypted
select * from Products;
Set Ansi_Nulls On;
Set Quoted_Identifier On;
Go
If Object_Id(N'dbo.vw_LowStockProducts', N'V') IS NOT NULL
    Drop View dbo.vw_LowStockProducts;
GO
Create View dbo.vw_LowStockProducts
With SchemaBinding, Encryption
As
    Select
        p.ProductID,
        p.ProductName,
        p.Price,
        p.Stock
    From dbo.Products AS p
    Where p.Stock < 5;
Go

---1. Create a table-valued function: fn_GetCustomerOrderHistory(@CustID) 
---Return: OrderID, OrderDate, TotalAmount. 
select * from OrderDetails;

Create  Function fn_GetCustomerOrdersHistory(@CustID Int)
Returns Table
As
Return
(
    Select 
        OrderID,
        OrderDate,
        TotalAmount
    From Orders
    Where CustID = @CustID
);
Select * From fn_GetCustomersOrdersHistory(5001);

---2. Create a function fn_GetCustomerLevel(@CustID) 
---Logic: 
---• Total purchase > 1,00,000 → "Platinum" 
---• 50,000–1,00,000 → "Gold" 
--• Else → "Silver"
Create Function fn_GetCustomerLevel(@CustID Int)
Returns Varchar(20)
As
Begin
    Declare @TotalPurchase Decimal(18,2);
    Declare @CustomerLevel Varchar(20);

      
    Select @TotalPurchase = IsNull(Sum(PurchaseAmount), 0)
    From Purchases
    where CustID = @CustID;

    
    If @TotalPurchase > 100000
        Set @CustomerLevel = 'Platinum';
    Else If @TotalPurchase BETWEEN 50000 AND 100000
        Set @CustomerLevel = 'Gold';
    Else
        Set @CustomerLevel = 'Silver';

    Return @CustomerLevel;


---1. Create a stored procedure to update product price 
--Rules: 
---• Old price must be logged in a PriceHistory table 
---• New price must be > 0 
---• If invalid, throw custom error.
Create Procedure UpdateProductPrice
    @ProductID Int,
    @NewPrice Decimal(10,2)
As
Begin
    Set Nocount On;
 If @NewPrice <= 0
    Begin
        Throw 50001, 'Invalid price. New price must be greater than zero.', 1;
    End
 Declare @OldPrice Decimal(10,2);
 Select @OldPrice = Price From Products Where ProductID = @ProductID;
 If @OldPrice IS NULL
    Begin
        Throw 50002, 'Product not found.', 1;
    End
    Begin Try
    Begin Transaction;
Insert Into PriceHistory(ProductID, OldPrice, ChangeDate)
               Values(@ProductID, @OldPrice, GETDATE());
 UPDATE Products
 Set Price = @NewPrice
 Where ProductID = @ProductID;
 Commit Transaction;
    End Try
    Begin Catch
        RollBack Transaction;
        Throw;
    End Catch
---2. Create a procedure sp_SearchOrders 
---Search orders by: 
---• Customer Name 
---• City 
---• Product Name 
----• Date range 
----(Any parameter can be NULL → Dynamic WHERE)

CREATE PROCEDURE dbo.sp_SearchOrders
    @CustomerName  NVARCHAR(100) = NULL,   -- e.g., partial or full name
    @City          NVARCHAR(100) = NULL,   -- e.g., 'Chennai'
    @ProductName   NVARCHAR(100) = NULL,   -- e.g., partial or full product name
    @FromDate      DATE = NULL,            -- start date (inclusive)
    @ToDate        DATE = NULL             -- end date (inclusive)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        o.OrderID,
        o.OrderDate,
        c.CustID,
        c.CustName,
        c.City,
        p.ProductID,
        p.ProductName,
        od.Qty,
        od.UnitPrice,
        LineTotal = od.Qty * od.UnitPrice
    FROM dbo.Orders AS o
    INNER JOIN dbo.Customers AS c
        ON c.CustID = o.CustID
    INNER JOIN dbo.OrderDetails AS od
        ON od.OrderID = o.OrderID
    INNER JOIN dbo.Products AS p
        ON p.ProductID = od.ProductID
    WHERE
        (@CustName Is Null Or c.CustName Like '%' + @CustName + '%')
        And (@City IS Null OR c.City Like '%' + @City + '%')
        And (@ProductName IS Null Or p.ProductName LIKE '%' + @ProductName + '%')
        And (@FromDate IS Null OR o.OrderDate >= @FromDate)
        And (@ToDate   IS Null Or o.OrderDate < DATEADD(DAY, 1, @ToDate))
    Order By
        o.OrderDate Desc, o.OrderID Desc;
End;
Go

---1. Create a trigger on Products 
--Prevent deletion of a product if it is part of any OrderDetails.

Create Trigger trg_PreventProductDeletion
On Products
After Delete
As
Begin
    
    If Exists(
        Select 1
        From OrderDetails od
        INNER JOIN deleted d ON od.ProductID = d.ProductID
    )
    Begin
        RaisError('Cannot delete product because it is referenced in OrderDetails.', 16, 1);
        RollBack Transaction;
    End
End;
---2. Create an AFTER UPDATE trigger on Payments 
---Log old and new payment values into a PaymentAudit table.


Create Table PaymentAudit (
    AuditID        Int Identity(1,1) Primary Key,
    PaymentID      Int Not Null,
    OldAmount      Decimal(18,2) Null,
    NewAmount      Decimal(18,2) Null,
    OldStatus      Varchar(50) Null,
    NewStatus      Varchar(50) Null,
    OldPaymentDate DateTime Null,
    NewPaymentDate DateTime Null,
    ChangedBy      SysName Null,        
    ChangedAt      DateTime Not Null Default GETDATE()
);


CREATE TABLE PaymentAudit (
    AuditID        BigInt Auto_Increment Primary Key,
    PaymentID      BigInt Not Null,
    OldAmount      Decimal(18,2),
    NewAmount      Decimal(18,2),
    OldStatus      Varchar(50),
    NewStatus      Varchar(50),
    OldPaymentDate DateTime,
    NewPaymentDate DateTime,
    ChangedBy      Varchar(255),        
    ChangedAt      DateTime Not Null Default Current_TimeStamp
);

---3. Create an INSTEAD OF DELETE trigger on Customers 
--Logic: 
---• If customer has orders → mark status as “Inactive” instead of deleting 
---• If no orders → allow deletion

Alter Table dbo.Customers Add Status Nvarchar(20) Not Null Default 'Active';


Create Trigger trg_Customers_InsteadOfDelete
On dbo.Customers
Instead Of Delete
As
Begin
    Set NoCount On;
   With ToDelete As (
        Select d.CustomerID
        From deleted AS d
    ),
    HasOrders As (
        Select td.CustomerID
        From ToDelete td
        Where Exists (
            Select 1
            From dbo.Orders o
            Where o.CustomerID = td.CustomerID
        )
    ),
    NoOrders As (
        Select td.CustomerID
        From ToDelete td
        Where Not Exists (
            Select 1
            From dbo.Orders o
            Where o.CustomerID = td.CustomerID
        )
    )
    
    Update c
    Set c.Status = N'Inactive'
    From dbo.Customers c
    INNER JOIN HasOrders ho
        ON ho.CustomerID = c.CustomerID;

    
    Delete c
    From dbo.Customers c
    INNER JOIN NoOrders no
        ON no.CustomerID = c.CustomerID;
End;
Go;

