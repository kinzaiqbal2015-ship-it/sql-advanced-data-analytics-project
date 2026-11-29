/*
PROJECT: SQL ADVANCED DATA ANALYTICS
MODULE 04: PART-TO-WHOLE ANALYSIS
PURPOSE: Measure each product category's contribution to overall sales.
SOURCE TABLES:
    gold.[gold.fact_sales]
    gold.[gold.dim_products]
*/

-- 1. Calculate sales for each category
SELECT
    p.category,
    SUM(f.sales_amount) AS total_sales
FROM gold.[gold.fact_sales] AS f
LEFT JOIN gold.[gold.dim_products] AS p
    ON p.product_key = f.product_key
GROUP BY p.category
ORDER BY total_sales DESC;

-- 2. Calculate each category's percentage contribution to total sales
WITH category_sales AS
(
    SELECT
        p.category,
        SUM(f.sales_amount) AS total_sales
    FROM gold.[gold.fact_sales] AS f
    LEFT JOIN gold.[gold.dim_products] AS p
        ON p.product_key = f.product_key
    GROUP BY p.category
)
SELECT
    category,
    total_sales,
    SUM(total_sales) OVER () AS overall_sales,
    CONCAT(
        ROUND(
            CAST(total_sales AS FLOAT)
            / NULLIF(SUM(total_sales) OVER (), 0) * 100,
            2
        ),
        '%'
    ) AS percentage_of_total
FROM category_sales
ORDER BY total_sales DESC;
