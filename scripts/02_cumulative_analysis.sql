/*
PROJECT: SQL ADVANCED DATA ANALYTICS
MODULE 02: CUMULATIVE ANALYSIS
PURPOSE: Calculate running sales totals and moving average prices over time.
SOURCE TABLE: gold.[gold.fact_sales]
*/

-- 1. Aggregate sales at monthly level
SELECT
    DATETRUNC(MONTH, order_date) AS order_date,
    SUM(sales_amount) AS total_sales
FROM gold.[gold.fact_sales]
WHERE order_date IS NOT NULL
GROUP BY DATETRUNC(MONTH, order_date)
ORDER BY DATETRUNC(MONTH, order_date);

-- 2. Calculate cumulative monthly sales
SELECT
    order_date,
    total_sales,
    SUM(total_sales) OVER (ORDER BY order_date) AS cumulative_sales
FROM
(
    SELECT
        DATETRUNC(MONTH, order_date) AS order_date,
        SUM(sales_amount) AS total_sales
    FROM gold.[gold.fact_sales]
    WHERE order_date IS NOT NULL
    GROUP BY DATETRUNC(MONTH, order_date)
) AS monthly_sales
ORDER BY order_date;

-- 3. Calculate yearly sales and moving average of yearly average price
SELECT
    order_date,
    total_sales,
    SUM(total_sales) OVER (ORDER BY order_date) AS cumulative_sales,
    AVG(avg_price) OVER (ORDER BY order_date) AS moving_avg_price
FROM
(
    SELECT
        DATETRUNC(YEAR, order_date) AS order_date,
        SUM(sales_amount) AS total_sales,
        AVG(price) AS avg_price
    FROM gold.[gold.fact_sales]
    WHERE order_date IS NOT NULL
    GROUP BY DATETRUNC(YEAR, order_date)
) AS yearly_sales
ORDER BY order_date;
