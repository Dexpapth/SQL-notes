
CREATE DATABASE BookStoreDB;
GO

USE BookStoreDB;
GO


CREATE TABLE Authors (
    AuthorID INT PRIMARY KEY IDENTITY(1,1),
    AuthorName VARCHAR(100) NOT NULL,
    Country VARCHAR(50)
);

CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY IDENTITY(1,1),
    CategoryName VARCHAR(50) NOT NULL
);

CREATE TABLE Books (
    BookID INT PRIMARY KEY IDENTITY(1,1),
    Title VARCHAR(150) NOT NULL,
    AuthorID INT,
    CategoryID INT,
    Price DECIMAL(10,2),
    Stock INT,
    FOREIGN KEY (AuthorID) REFERENCES Authors(AuthorID),
    FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY IDENTITY(1,1),
    CustomerName VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    City VARCHAR(50)
);

CREATE TABLE Orders (
    OrderID INT PRIMARY KEY IDENTITY(1,1),
    CustomerID INT,
    OrderDate DATE DEFAULT GETDATE(),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

CREATE TABLE OrderDetails (
    OrderDetailID INT PRIMARY KEY IDENTITY(1,1),
    OrderID INT,
    BookID INT,
    Quantity INT,
    UnitPrice DECIMAL(10,2),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (BookID) REFERENCES Books(BookID)
);


INSERT INTO Authors (AuthorName, Country)
VALUES
('George Orwell', 'United Kingdom'),
('Harper Lee', 'United States'),
('Paulo Coelho', 'Brazil');

INSERT INTO Categories (CategoryName)
VALUES
('Fiction'),
('Classic'),
('Philosophy');

INSERT INTO Books (Title, AuthorID, CategoryID, Price, Stock)
VALUES
('1984', 1, 1, 15.99, 50),
('To Kill a Mockingbird', 2, 2, 12.99, 35),
('The Alchemist', 3, 3, 18.50, 40);

INSERT INTO Customers (CustomerName, Email, City)
VALUES
('Alice Johnson', 'alice@example.com', 'Boston'),
('Michael Smith', 'michael@example.com', 'Seattle');

INSERT INTO Orders (CustomerID)
VALUES (1), (2);

INSERT INTO OrderDetails (OrderID, BookID, Quantity, UnitPrice)
VALUES
(1, 1, 2, 15.99),
(1, 3, 1, 18.50),
(2, 2, 1, 12.99);


-

SELECT * FROM Books;

SELECT Title, Price
FROM Books
WHERE Price > 15;

SELECT Title, Price
FROM Books
ORDER BY Price DESC;



SELECT
    b.Title,
    a.AuthorName,
    c.CategoryName,
    b.Price
FROM Books b
INNER JOIN Authors a ON b.AuthorID = a.AuthorID
INNER JOIN Categories c ON b.CategoryID = c.CategoryID;


SELECT COUNT(*) AS TotalBooks
FROM Books;

SELECT AVG(Price) AS AveragePrice
FROM Books;

SELECT SUM(Price * Stock) AS InventoryValue
FROM Books;



SELECT
    c.CategoryName,
    COUNT(*) AS NumberOfBooks
FROM Books b
INNER JOIN Categories c ON b.CategoryID = c.CategoryID
GROUP BY c.CategoryName;



SELECT Title, Price
FROM Books
WHERE Price > (
    SELECT AVG(Price)
    FROM Books
);



CREATE VIEW vw_BookInventory AS
SELECT
    Title,
    Price,
    Stock,
    (Price * Stock) AS StockValue
FROM Books;


SELECT * FROM vw_BookInventory;


CREATE PROCEDURE GetBooksByCategory
    @CategoryName VARCHAR(50)
AS
BEGIN
    SELECT
        b.Title,
        b.Price
    FROM Books b
    INNER JOIN Categories c ON b.CategoryID = c.CategoryID
    WHERE c.CategoryName = @CategoryName;
END;
GO

EXEC GetBooksByCategory 'Fiction';


CREATE FUNCTION fn_TotalOrderAmount (@OrderID INT)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @Total DECIMAL(10,2);

    SELECT @Total = SUM(Quantity * UnitPrice)
    FROM OrderDetails
    WHERE OrderID = @OrderID;

    RETURN ISNULL(@Total, 0);
END;
GO


SELECT dbo.fn_TotalOrderAmount(1) AS OrderTotal;


CREATE TRIGGER trg_UpdateBookStock
ON OrderDetails
AFTER INSERT
AS
BEGIN
    UPDATE b
    SET b.Stock = b.Stock - i.Quantity
    FROM Books b
    INNER JOIN inserted i ON b.BookID = i.BookID;
END;
GO



WITH ExpensiveBooks AS (
    SELECT Title, Price
    FROM Books
    WHERE Price > 15
)
SELECT * FROM ExpensiveBooks;


SELECT
    Title,
    Price,
    RANK() OVER (ORDER BY Price DESC) AS PriceRank
FROM Books;



BEGIN TRANSACTION;

UPDATE Books
SET Stock = Stock - 1
WHERE BookID = 1;

IF @@ERROR <> 0
    ROLLBACK TRANSACTION;
ELSE
    COMMIT TRANSACTION;

