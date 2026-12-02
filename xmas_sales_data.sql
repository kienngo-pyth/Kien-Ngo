USE fp20c12
GO

--1
SELECT * FROM dbo.country

SELECT COUNT(*) FROM dbo.country

SELECT * FROM dbo.purchase_type

SELECT COUNT(*) FROM dbo.purchase_type 

SELECT TOP(100) * FROM dbo.xmas_sales

SELECT COUNT(*) AS nb_rows FROM dbo.xmas_sales 

--2

SELECT MIN(YEAR(date)) AS min_year, MAX(YEAR(date)) AS max_year FROM dbo.xmas_sales 

SELECT YEAR(date) AS [year], EOMONTH(date) AS end_date_of_month, COUNT(*) AS nb_rows
FROM dbo.xmas_sales 
GROUP BY YEAR(date), EOMONTH(date)
ORDER BY [year], end_date_of_month

SELECT CASE WHEN MONTH(end_date_of_month) = 1 
    THEN CONCAT([year] - 1, '-', [year]) 
    ELSE CONCAT([year], '-', [year] + 1) 
END AS xmas_season, 
    [year], end_date_of_month, nb_rows
FROM 
(SELECT YEAR(date) AS [year], EOMONTH(date) AS end_date_of_month, COUNT(*) AS nb_rows
    FROM dbo.xmas_sales 
    GROUP BY YEAR(date), EOMONTH(date)

) m
ORDER BY xmas_season, end_date_of_month

SELECT DATEPART(WEEKDAY, [date]) AS [weekday], COUNT(*) AS nb_rows
FROM dbo.xmas_sales
GROUP BY DATEPART(WEEKDAY, [date])
ORDER BY [weekday]

SELECT DATEPART(HOUR, [time]) AS [hour], COUNT(*) AS nb_rows
FROM dbo.xmas_sales
GROUP BY DATEPART(HOUR, [time])
ORDER BY [hour]

SELECT * FROM dbo.country

SELECT country, city
FROM dbo.xmas_sales
GROUP BY country, city
ORDER BY country, city

SELECT DISTINCT customer_age_range FROM dbo.xmas_sales ORDER BY customer_age_range

SELECT DISTINCT gender FROM dbo.xmas_sales ORDER BY gender 

SELECT product_category FROM dbo.xmas_sales GROUP BY product_category ORDER BY product_category

SELECT product_category, product_name
FROM dbo.xmas_sales
GROUP BY product_category, product_name
ORDER BY product_category, product_name

SELECT * FROM dbo.purchase_type ORDER BY purchase_type
SELECT DISTINCT purchase_type FROM dbo.xmas_sales ORDER BY purchase_type

SELECT DISTINCT payment_method FROM dbo.xmas_sales ORDER BY payment_method

SELECT DISTINCT xmas_budget FROM dbo.xmas_sales ORDER BY xmas_budget


--4
GO
CREATE OR ALTER VIEW dbo.v_xmas_sales AS 
SELECT 
    CASE WHEN MONTH([date]) = 1 THEN YEAR([date]) - 1 ELSE YEAR([date]) END AS xmas_year,
    CASE WHEN MONTH([date]) = 1 
        THEN CONCAT(YEAR([date]) - 1, '-', YEAR([date]) ) 
        ELSE CONCAT(YEAR([date]) , '-', YEAR([date]) + 1) 
    END AS xmas_season, 
    YEAR([date]) AS [year], EOMONTH([date]) AS end_date_of_month,
DATEPART(WEEKDAY, [date]) AS [weekday], 
CASE DATEPART(WEEKDAY, [date]) 
    WHEN 1 THEN 'Sunday'
    WHEN 2 THEN 'Monday'
    WHEN 3 THEN 'Tuesday'
    WHEN 4 THEN 'Wednesday' 
    WHEN 5 THEN 'Thursday'
    WHEN 6 THEN 'Friday' 
    WHEN 7 THEN 'Saturday'
END AS [weekday_name],
DATEPART(HOUR, [time]) AS [hour],
s.*
FROM dbo.xmas_sales s
WHERE EOMONTH([date]) <> '2018-01-31'
GO
