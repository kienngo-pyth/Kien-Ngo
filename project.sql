USE fp20c12
GO

--1
;WITH xmas_sales AS (	
	SELECT
	CASE WHEN MONTH([date]) = 1 
	THEN YEAR ([date]) - 1
	ELSE YEAR ([date]) END AS xmas_year,
	CASE WHEN MONTH ([date]) = 1
		THEN CONCAT(YEAR([date]) - 1, '-', YEAR([date]))
		ELSE CONCAT(YEAR([date]), '-', YEAR([date]) + 1)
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
		END AS weekday_name,
		DATEPART(HOUR, [time]) AS [hour],
		s.*
	FROM dbo.xmas_sales s
	WHERE EOMONTH([date]) <> '2018-01-31'
), s AS (
	SELECT xmas_year, xmas_season, SUM(total_sales) AS sales, SUM(quantity) AS quantity, SUM(cost) AS cost, SUM(profit) AS profit
	FROM xmas_sales
	GROUP BY xmas_year, xmas_season
)
SELECT xmas_year, xmas_season, ROUND(1.0 * sales / 1000000, 2) AS sales, ROUND(1.0 * quantity / 1000, 1) AS quantity, ROUND(1.0 * cost / 1000000, 2) AS cost, ROUND(1.0 * profit / 1000000, 2) AS profit
FROM s

--2
GO
CREATE OR ALTER VIEW dbo.v_xmas_sales AS
	SELECT
	CASE WHEN MONTH([date]) = 1 
	THEN YEAR ([date]) - 1
	ELSE YEAR ([date]) END AS xmas_year,
	CASE WHEN MONTH ([date]) = 1
		THEN CONCAT(YEAR([date]) - 1, '-', YEAR([date]))
		ELSE CONCAT(YEAR([date]), '-', YEAR([date]) + 1)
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
		END AS weekday_name,
		DATEPART(HOUR, [time]) AS [hour],
		s.*
	FROM dbo.xmas_sales s
	WHERE EOMONTH([date]) <> '2018-01-31'
GO

SELECT * from dbo.v_xmas_sales

SELECT MAX(xmas_year) FROM dbo.v_xmas_sales

; WITH s AS (
    SELECT xmas_year, xmas_season, SUM(total_sales) AS sales, SUM(quantity) AS quantity, SUM(cost) AS cost, SUM(profit) AS profit
    FROM dbo.v_xmas_sales
    GROUP BY xmas_year, xmas_season
), r AS (
    SELECT s.xmas_year, s.xmas_season,
           s.sales, prev.sales AS sales_prev_season, (s.sales - prev.sales) / prev.sales AS sales_growth_percentage,
           s.quantity, prev.quantity AS quantity_prev_season, (s.quantity - prev.quantity) * 1.0 / prev.quantity AS quantity_growth_percentage,
           s.profit, prev.profit AS profit_prev_season, (s.profit - prev.profit) / prev.profit AS profit_growth_percentage
    FROM s, s prev
    WHERE s.xmas_year = (SELECT MAX(xmas_year) FROM dbo.v_xmas_sales)
      AND prev.xmas_year = s.xmas_year - 1
)
SELECT xmas_year, xmas_season,
       ROUND(sales / POWER(10, 6), 2) AS sales, ROUND(sales_prev_season / POWER(10, 6), 2) AS sales_prev_season, ROUND(sales_growth_percentage, 3) AS sales_growth_percentage,
       ROUND(quantity / POWER(10, 3), 1) AS quantity, ROUND(quantity_prev_season / POWER(10, 3), 1) AS quantity_prev_season, ROUND(quantity_growth_percentage, 3) AS quantity_growth_percentage,
       ROUND(profit / POWER(10, 6), 2) AS profit, ROUND(profit_prev_season / POWER(10, 6), 2) AS profit_prev_season, ROUND(profit_growth_percentage, 3) AS profit_growth_percentage
FROM r

--3
; WITH s AS (
    SELECT xmas_year, xmas_season, SUM(total_sales) AS sales
    FROM dbo.v_xmas_sales
    GROUP BY xmas_year, xmas_season
)
SELECT s.xmas_year, s.xmas_season,
       ROUND(s.sales / POWER(10, 6), 2) AS sales, ROUND(prev.sales / POWER(10, 6), 2) AS sales_prev_season,
       ROUND((s.sales - prev.sales) / prev.sales, 3) AS growth_yoy
FROM s
JOIN s prev ON s.xmas_year = prev.xmas_year + 1

--4
; WITH xmas_season_sales AS (
    SELECT xmas_year, xmas_season, SUM(total_sales) AS sales
    FROM dbo.v_xmas_sales
    GROUP BY xmas_year, xmas_season
), s AS (
    SELECT xmas_year, purchase_type, SUM(total_sales) AS sales
    FROM dbo.v_xmas_sales
    GROUP BY xmas_year, purchase_type
)
SELECT x.xmas_year, x.xmas_season, s.purchase_type,
       ROUND(s.sales / POWER(10, 6), 2) AS sales,
       ROUND(x.sales / POWER(10, 6), 2) AS total_sales,
       ROUND(s.sales / x.sales, 3) AS sales_ratio
FROM s
JOIN xmas_season_sales x ON s.xmas_year = x.xmas_year
ORDER BY x.xmas_year, s.purchase_type

--5
SELECT country, ROUND(SUM(total_sales) / POWER(10, 6), 2) AS sales
FROM dbo.v_xmas_sales
GROUP BY country
ORDER BY sales DESC

SELECT country, city, ROUND(SUM(total_sales) / POWER(10, 6), 2) AS sales
FROM dbo.v_xmas_sales
GROUP BY country, city
ORDER BY country, sales DESC

--6
; WITH s AS (
    SELECT xmas_year, xmas_season, country, SUM(total_sales) AS sales
    FROM dbo.v_xmas_sales
    GROUP BY xmas_year, xmas_season, country
)
SELECT s.xmas_year, s.xmas_season, s.country,
       ROUND(s.sales / POWER(10, 6), 2) AS sales,
       ROUND(prev.sales / POWER(10, 6), 2) AS prev_sales,
       (s.sales - prev.sales) / prev.sales AS sales_growth_percentage
FROM s
LEFT JOIN s prev ON s.xmas_year = prev.xmas_year + 1 AND s.country = prev.country
WHERE s.xmas_year = (SELECT MAX(xmas_year) FROM dbo.v_xmas_sales)
ORDER BY xmas_year, sales DESC

--7
DECLARE @total_sales DECIMAL(18, 0) = (SELECT SUM(total_sales) FROM dbo.v_xmas_sales);

SELECT customer_age_range, SUM(total_sales) AS sales, SUM(total_sales) * 1.0 / @total_sales AS sales_proportion
FROM dbo.v_xmas_sales
GROUP BY customer_age_range

DECLARE @total_sales DECIMAL(18, 0) = (SELECT SUM(total_sales) FROM dbo.v_xmas_sales);

SELECT gender, SUM(total_sales) AS sales, SUM(total_sales) * 1.0 / @total_sales AS sales_proportion
FROM dbo.v_xmas_sales
GROUP BY gender
ORDER BY gender

DECLARE @total_sales DECIMAL(18, 0) = (SELECT SUM(total_sales) FROM dbo.v_xmas_sales);

SELECT purchase_type, SUM(total_sales) AS sales, ROUND(SUM(total_sales) * 1.0 / @total_sales, 3) AS sales_proportion
FROM dbo.v_xmas_sales
GROUP BY purchase_type
ORDER BY purchase_type

--8
; WITH t AS (
    SELECT customer_age_range, SUM(total_sales) AS sales
    FROM dbo.v_xmas_sales
    GROUP BY customer_age_range
), s AS (
    SELECT customer_age_range, purchase_type, SUM(total_sales) AS sales
    FROM dbo.v_xmas_sales
    GROUP BY customer_age_range, purchase_type
)
SELECT s.customer_age_range, s.purchase_type,
       ROUND(s.sales / POWER(10, 6), 2) AS sales, ROUND(t.sales / POWER(10, 6), 2) AS total_sales,
       ROUND(s.sales / t.sales, 3) AS sales_proportion
FROM s
LEFT JOIN t ON s.customer_age_range = t.customer_age_range
ORDER BY customer_age_range, purchase_type

; WITH t AS (
    SELECT customer_age_range, SUM(total_sales) AS sales
    FROM dbo.v_xmas_sales
    GROUP BY customer_age_range
), s AS (
    SELECT customer_age_range, payment_method, SUM(total_sales) AS sales
    FROM dbo.v_xmas_sales
    GROUP BY customer_age_range, payment_method
)
SELECT s.customer_age_range, s.payment_method,
       ROUND(s.sales / POWER(10, 6), 2) AS sales, ROUND(t.sales / POWER(10, 6), 2) AS total_sales,
       ROUND(s.sales / t.sales, 3) AS sales_proportion
FROM s
LEFT JOIN t ON s.customer_age_range = t.customer_age_range
ORDER BY customer_age_range, payment_method

--9
DECLARE @total_sales DECIMAL(18, 0) = (SELECT SUM(total_sales) FROM dbo.v_xmas_sales);

; WITH s AS (
    SELECT product_category, SUM(total_sales) AS sales, AVG(unit_price) AS avg_unit_price, SUM(profit) AS profit, SUM(profit) / SUM(total_sales) AS profit_ratio
    FROM dbo.v_xmas_sales
    GROUP BY product_category
)
SELECT product_category, ROUND(s.sales / POWER(10, 6), 2) AS sales,
ROUND(sales / @total_sales, 3) AS sales_proportion,
ROUND(avg_unit_price, 2) AS avg_unit_price, ROUND(profit_ratio, 4) AS profit_ratio
FROM s
ORDER BY product_category

DECLARE @total_sales DECIMAL(18, 0) = (SELECT SUM(total_sales) FROM dbo.v_xmas_sales);

; WITH s AS (
    SELECT product_category, product_name,
    SUM(total_sales) AS sales, SUM(quantity) AS quantity,
    MIN(unit_price) AS min_unit_price, MAX(unit_price) AS max_unit_price, AVG(unit_price) AS avg_unit_price,
    SUM(profit) AS profit, SUM(profit) / SUM(total_sales) AS profit_ratio
    FROM dbo.v_xmas_sales
    GROUP BY product_category
)
SELECT product_category, ROUND(s.sales / POWER(10, 6), 2) AS sales,
ROUND(sales / @total_sales, 3) AS sales_proportion, quantity,
ROUND(min_unit_price, 2) AS min_unit_price, ROUND(max_unit_price, 2) AS max_unit_price, ROUND(avg_unit_price, 2) AS avg_unit_price,
ROUND(profit_ratio, 4) AS profit_ratio
FROM s
ORDER BY product_category, product_name

--10
SELECT gender, weekday, weekday_name, COUNT(*) AS nb_orders
FROM dbo.v_xmas_sales
GROUP BY gender, weekday, weekday_name
ORDER BY gender, weekday

SELECT [hour], COUNT(*) AS nb_orders
FROM dbo.v_xmas_sales
GROUP BY [hour]
ORDER BY [hour]
