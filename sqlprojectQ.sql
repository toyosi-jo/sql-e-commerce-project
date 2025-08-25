-- SQL PROJECT QUESTIONS
USE ECOMMERCE;
-- Q1
/* 1. Total Sales by Employee: 
- Write a query to calculate the total sales (in dollars) 
made by each employee, considering the quantity and unit price of products sold.*/
-- SOL
SELECT e.EmployeeID,
       CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
       SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS TotalSales
FROM Employees e
JOIN Orders o ON e.EmployeeID = o.EmployeeID
JOIN OrderDetails od ON o.OrderID = od.OrderID
GROUP BY e.EmployeeID, e.FirstName, e.LastName
ORDER BY TotalSales DESC;

-- Q2
/* 2. Top 5 Customers by Sales:
- Identify the top 5 customers who have generated the most revenue. 
Show the customer’s name and the total amount they’ve spent.*/
-- SOL
SELECT c.CustomerID,
       c.CustomerName,
       SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS TotalSpent
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
GROUP BY c.CustomerID, c.CustomerName
ORDER BY TotalSpent DESC
LIMIT 5;

-- Q3
/* 3. Monthly Sales Trend:
- Write a query to display the total 
sales amount for each month in the year 1997.*/
-- SOL
SELECT MONTH(o.OrderDate) AS Month,
       SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS TotalSales
FROM Orders o
JOIN OrderDetails od ON o.OrderID = od.OrderID
WHERE YEAR(o.OrderDate) = 1997
GROUP BY MONTH(o.OrderDate)
ORDER BY Month;

-- Q4
/* 4. Order Fulfilment Time:
   - Calculate the average time (in days) taken to fulfil 
an order for each employee. Assuming shipping takes 3 or 5 
days respectively depending on if the item was ordered in 1996 or 1997.*/
-- SOL
SELECT e.EmployeeID,
       CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
       AVG(
           CASE 
              WHEN YEAR(o.OrderDate) = 1996 THEN 3
              WHEN YEAR(o.OrderDate) = 1997 THEN 5
           END
       ) AS AvgFulfilmentDays
FROM Employees e
JOIN Orders o ON e.EmployeeID = o.EmployeeID
GROUP BY e.EmployeeID, e.FirstName, e.LastName;

-- Q5
/* 5. Products by Category with No Sales:
- List the customers operating in London and total sales for each. */
-- SOL
SELECT c.CustomerName,
       SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS TotalSales
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
WHERE c.City = 'London'
GROUP BY c.CustomerName;

-- Q6
/* 6. Customers with Multiple Orders on the Same Date:
- Write a query to find customers who have placed more 
than one order on the same date. */
-- SOL
SELECT c.CustomerName,
       o.OrderDate,
       COUNT(o.OrderID) AS OrderCount
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerName, o.OrderDate
HAVING COUNT(o.OrderID) > 1;

-- Q7
/* 7. Average Discount per Product:
- Calculate the average discount given per product 
across all orders. Round to 2 decimal places. */
-- SOL
SELECT p.ProductName,
       ROUND(AVG(od.Discount), 2) AS AvgDiscount
FROM Products p
JOIN OrderDetails od ON p.ProductID = od.ProductID
GROUP BY p.ProductName;

-- Q8
/* 8. Products Ordered by Each Customer:
- For each customer, list the products they 
have ordered along with the total quantity of 
each product ordered. */
-- SOL
SELECT c.CustomerName,
       p.ProductName,
       SUM(od.Quantity) AS TotalQuantity
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID
GROUP BY c.CustomerName, p.ProductName
ORDER BY c.CustomerName, TotalQuantity DESC;

-- Q9
/* 9. Employee Sales Ranking:
- Rank employees based on their total sales. 
Show the employee name, total sales, and their rank. */
-- SOL
SELECT e.EmployeeID,
       CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
       SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS TotalSales,
       RANK() OVER (ORDER BY SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) DESC) AS RankPosition
FROM Employees e
JOIN Orders o ON e.EmployeeID = o.EmployeeID
JOIN OrderDetails od ON o.OrderID = od.OrderID
GROUP BY e.EmployeeID, e.FirstName, e.LastName;

-- Q10
/* 10. Sales by Country and Category:
- Write a query to display the total sales 
amount for each product category, grouped by country. */
-- SOL
SELECT c.Country,
       cat.CategoryName,
       SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS TotalSales
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID
JOIN Categories cat ON p.CategoryID = cat.CategoryID
GROUP BY c.Country, cat.CategoryName
ORDER BY c.Country, TotalSales DESC;

-- Q11
/* 11. Year-over-Year Sales Growth:
- Calculate the percentage growth in sales from one 
year to the next for each product. */
-- SOL
SELECT p.ProductName,
       YEAR(o.OrderDate) AS Year,
       SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS YearlySales,
       LAG(SUM(od.Quantity * od.UnitPrice * (1 - od.Discount))) 
            OVER (PARTITION BY p.ProductName ORDER BY YEAR(o.OrderDate)) AS PrevYearSales,
       ROUND(
            (SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) - 
             LAG(SUM(od.Quantity * od.UnitPrice * (1 - od.Discount))) 
                 OVER (PARTITION BY p.ProductName ORDER BY YEAR(o.OrderDate))
            ) / 
            LAG(SUM(od.Quantity * od.UnitPrice * (1 - od.Discount))) 
                 OVER (PARTITION BY p.ProductName ORDER BY YEAR(o.OrderDate)) * 100, 2
       ) AS YoYGrowthPercent
FROM Orders o
JOIN OrderDetails od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID
GROUP BY p.ProductName, YEAR(o.OrderDate)
ORDER BY p.ProductName, Year;

-- Q12
/* 12. Order Quantity Percentile:
- Calculate the percentile rank of each order 
based on the total quantity of products in the order. */
-- SOL
SELECT o.OrderID,
       SUM(od.Quantity) AS TotalQuantity,
       PERCENT_RANK() OVER (ORDER BY SUM(od.Quantity)) AS PercentileRank
FROM Orders o
JOIN OrderDetails od ON o.OrderID = od.OrderID
GROUP BY o.OrderID
ORDER BY PercentileRank DESC;
 
-- Q13
/* 13. Products Never Reordered:
- Identify products that have been sold but 
have never been reordered (ordered only once). */
-- SOL
SELECT p.ProductName
FROM Products p
JOIN OrderDetails od ON p.ProductID = od.ProductID
GROUP BY p.ProductName
HAVING COUNT(DISTINCT od.OrderID) = 1;

-- Q14
/* 14. Most Valuable Product by Revenue:
- Write a query to find the product that 
has generated the most revenue in each category. */
-- SOL
SELECT CategoryName,
       ProductName,
       MAX(TotalRevenue) AS MaxRevenue
FROM (
    SELECT cat.CategoryName,
           p.ProductName,
           SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS TotalRevenue
    FROM Products p
    JOIN Categories cat ON p.CategoryID = cat.CategoryID
    JOIN OrderDetails od ON p.ProductID = od.ProductID
    GROUP BY cat.CategoryName, p.ProductName
) AS sub
GROUP BY CategoryName, ProductName
ORDER BY CategoryName, MaxRevenue DESC;

-- Q15 
/* 15. Complex Order Details:
- Identify orders where the total price of 
all items exceeds $100 and contains 
at least one product with 
a discount of 5% or more. */
-- SOL
SELECT o.OrderID,
       SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS OrderTotal
FROM Orders o
JOIN OrderDetails od ON o.OrderID = od.OrderID
GROUP BY o.OrderID
HAVING SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) > 100
   AND SUM(CASE WHEN od.Discount >= 0.05 THEN 1 ELSE 0 END) > 0;
