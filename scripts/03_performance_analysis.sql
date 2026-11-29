/*
PROJECT: SQL ADVANCED DATA ANALYTICS
MODULE 03: PERFORMANCE ANALYSIS
PURPOSE: Compare yearly product sales with average sales and previous-year sales.
SOURCE TABLES:
    gold.[gold.fact_sales]
    gold.[gold.dim_products]
*/

-- 1. Aggregate yearly sales for each product
SELECT
    YEAR(f.order_date) AS order_year,
    p.product_name,
    SUM(f.sales_amount) AS current_sales
FROM gold.[gold.fact_sales] AS f
LEFT JOIN gold.[gold.dim_products] AS p
    ON f.product_key = p.product_key
WHERE f.order_date IS NOT NULL
GROUP BY YEAR(f.order_date), p.product_name
ORDER BY p.product_name, order_year;

-- 2. Compare current sales with average sales and previous-year sales
WITH yearly_product_sales AS
(
    SELECT
        YEAR(f.order_date) AS order_year,
        p.product_name,
        SUM(f.sales_amount) AS current_sales
    FROM gold.[gold.fact_sales] AS f
    LEFT JOIN gold.[gold.dim_products] AS p
        ON f.product_key = p.product_key
    WHERE f.order_date IS NOT NULL
    GROUP BY YEAR(f.order_date), p.product_name
)
SELECT
    order_year,
    product_name,
    current_sales,
    AVG(current_sales) OVER (PARTITION BY product_name) AS avg_sales,
    current_sales
        - AVG(current_sales) OVER (PARTITION BY product_name) AS avg_diff,
    CASE
        WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_name) > 0
            THEN 'above_avg'
        WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_name) < 0
            THEN 'below_avg'
        ELSE 'avg'
    END AS avg_change,
    LAG(current_sales) OVER (
        PARTITION BY product_name ORDER BY order_year
    ) AS previous_sales,
    current_sales
        - LAG(current_sales) OVER (
            PARTITION BY product_name ORDER BY order_year
        ) AS previous_year_diff,
    CASE
        WHEN current_sales - LAG(current_sales) OVER (
            PARTITION BY product_name ORDER BY order_year
        ) > 0 THEN 'increased'
        WHEN current_sales - LAG(current_sales) OVER (
            PARTITION BY product_name ORDER BY order_year
        ) < 0 THEN 'decreased'
        ELSE 'no_change'
    END AS previous_year_change
FROM yearly_product_sales
ORDER BY product_name, order_year;
