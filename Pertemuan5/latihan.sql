USE PBDModul5;

---Bagian 1: Subquery & Correlated Subquery 
--Latihan 1: Produk di Atas Rata-rata
SELECT Name, ListPrice 
FROM Product 
WHERE ListPrice > (SELECT AVG(ListPrice) FROM Product); 

--Latihan 2: Pelanggan Tanpa Transaksi (EXISTS)  
SELECT CustomerID FROM Customer c 
WHERE NOT EXISTS ( 
	SELECT 1 FROM SalesOrder s WHERE s.CustomerID = c.CustomerID 
);

--Latihan 3: Produk Terlaris (Top 1 per Category - Logic)  
SELECT Name, ListPrice, ProductCategoryID 
FROM Product p1 
WHERE ListPrice = ( 
	SELECT MAX(ListPrice) 
	FROM Product p2 
	WHERE p2.ProductCategoryID = p1.ProductCategoryID 
); 

--Latihan 4: Order Detail dengan Subquery di FROM  
SELECT AVG(OrderTotal) 
FROM ( 
	SELECT SalesOrderID, SUM(LineTotal) as OrderTotal 
	FROM SalesOrderDetail 
	GROUP BY SalesOrderID 
) AS SubTable; 


---Bagian 2: Common Table Expressions (CTE) 
--Latihan 5: Total Penualan per Sales Person  
WITH SalesStats AS ( 
	SELECT SalesPersonID, SUM(TotalDue) as TotalSales 
	FROM SalesOrder 
	WHERE SalesPersonID IS NOT NULL 
	GROUP BY SalesPersonID 
) 
SELECT * FROM SalesStats WHERE TotalSales > 1000000;

--Latihan 6: Analisis Produk (CTE Ganda)  
WITH RedProducts AS ( 
	SELECT ProductID, Name FROM Product WHERE Color = 'Red' 
), 
ExpensiveProducts AS ( 
	SELECT ProductID FROM Product WHERE ListPrice > 1000 
) 
SELECT r.Name 
FROM RedProducts r 
JOIN ExpensiveProducts e ON r.ProductID = e.ProductID; 

--Latihan 7: Penjualan Tahun 2023 vs 2024  
WITH Sales23 AS ( 
	SELECT SUM(TotalDue) as Total FROM SalesOrder WHERE 
YEAR(OrderDate) = 2023 
), Sales24 AS ( 
	SELECT SUM(TotalDue) as Total FROM SalesOrder WHERE 
YEAR(OrderDate) = 2024 
) 
SELECT Sales23.Total as Sales2023, Sales24.Total as Sales2024 
FROM Sales23, Sales24; 

--Latihan 8: Hierarki Kategori (Recursive CTE)  
WITH CategoryTree AS ( 
	SELECT ID, ParentID, Name, 0 AS Level 
	FROM Category WHERE ParentID IS NULL 
	UNION ALL 
	SELECT c.ID, c.ParentID, c.Name, ct.Level + 1 
	FROM Category c 
	JOIN CategoryTree ct ON c.ParentID = ct.ID 
) 
SELECT * FROM CategoryTree; 

---Bagian 3: SET Operators (UNION, INTERSECT, EXCEPT) 
--Latihan 9: Katalog Produk Gabungan  
SELECT Name FROM Product WHERE Color = 'Blue' 
UNION 
SELECT Name FROM Product WHERE Color = 'Yellow'; 
--Latihan 10: Pelanggan Setia (INTERSECT)  
SELECT CustomerID FROM SalesOrder WHERE YEAR(OrderDate) = 2022 
INTERSECT 
SELECT CustomerID FROM SalesOrder WHERE YEAR(OrderDate) = 2023;
--Latihan 11: Produk Tidak Laku (EXCEPT) 
SELECT ProductID FROM Product 
EXCEPT 
SELECT ProductID FROM SalesOrderDetail; 

---Bagian 4: Grouping Sets (ROLLUP & CUBE) 
--Latihan 12: Laporan Penjualan Bertingkat (ROLLUP)  
SELECT YEAR(OrderDate) as Year, MONTH(OrderDate) as Month, 
SUM(TotalDue) as Total 
FROM SalesOrder 
GROUP BY ROLLUP(YEAR(OrderDate), MONTH(OrderDate)); 

--Latihan 13: Analisis Dimensi Silang (CUBE)  
SELECT ProductID, LocationID, SUM(Quantity) 
FROM ProductInventory 
GROUP BY CUBE(ProductID, LocationID); 

--Latihan 14: Mengidentifikasi Baris Total (GROUPING)  
SELECT 
	CASE WHEN GROUPING(YEAR(OrderDate)) = 1 THEN 'Grand Total' ELSE 
CAST(YEAR(OrderDate) AS VARCHAR) END as Year, 
	SUM(TotalDue) 
FROM SalesOrder 
GROUP BY ROLLUP(YEAR(OrderDate));
--Latihan 15: Grouping Sets Spesifik  
SELECT YEAR(OrderDate), CustomerID, SUM(TotalDue) 
FROM SalesOrder 
WHERE YEAR(OrderDate) = 2023 
GROUP BY GROUPING SETS ( (YEAR(OrderDate)), (CustomerID) ); 

---Bagian 5: Window Functions (Analisis Modern) 
--Latihan 16: Ranking Penjualan (ROW_NUMBER)  
SELECT SalesOrderID, OrderDate, 
	ROW_NUMBER() OVER(ORDER BY OrderDate DESC) as Urutan 
FROM SalesOrder; 

--Latihan 17: Ranking Juara per Wilayah (PARTITION BY)  
SELECT TerritoryID, SalesPersonID, SalesYTD, 
	RANK() OVER(PARTITION BY TerritoryID ORDER BY SalesYTD DESC) 
as RankWilayah 
FROM SalesPerson;

--Latihan 18: Running Total (Kumulatif)  
SELECT SalesOrderID, OrderDate, TotalDue, 
	SUM(TotalDue) OVER(ORDER BY OrderDate ROWS BETWEEN UNBOUNDED 
PRECEDING AND CURRENT ROW) as RunningTotal 
FROM SalesOrder; 

--Latihan 19: Perbandingan dengan Order Sebelumnya (LAG)  
SELECT SalesOrderID, TotalDue, 
	LAG(TotalDue, 1, 0) OVER(ORDER BY SalesOrderID) as 
PreviousOrderAmt, 
	TotalDue - LAG(TotalDue, 1, 0) OVER(ORDER BY SalesOrderID) as 
Diff 
FROM SalesOrder;

--Latihan 20: Persentil Harga Produk (NTILE)  
SELECT Name, ListPrice, 
	NTILE(4) OVER(ORDER BY ListPrice) as PriceQuartile 
FROM Product 
WHERE ListPrice > 0;