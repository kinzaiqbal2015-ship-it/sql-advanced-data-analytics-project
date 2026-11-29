/*
PROJECT: SQL ADVANCED DATA ANALYTICS
MODULE 05: DATA SEGMENTATION
PURPOSE:
    1. Group products into cost ranges.
    2. Segment customers based on spending and customer lifespan.
SOURCE TABLES:
    gold.[gold.fact_sales]
    gold.[gold.dim_customers]
    gold.[gold.dim_products]
*/

-- 1. Assign products to cost ranges
SELECT
    product_key,
    product_name,
    cost,
    CASE
        WHEN cost < 100 THEN '0-100'
        WHEN cost BETWEEN 100 AND 500 THEN '100-500'
        WHEN cost BETWEEN 500 AND 1000 THEN '500-1000'
        ELSE 'above 1000'
    END AS cost_range
FROM gold.[gold.dim_products];

-- 2. Count products in each cost range
WITH product_segmentation AS
(
    SELECT
        product_key,
        product_name,
        cost,
        CASE
            WHEN cost < 100 THEN '0-100'
            WHEN cost BETWEEN 100 AND 500 THEN '100-500'
            WHEN cost BETWEEN 500 AND 1000 THEN '500-1000'
            ELSE 'above 1000'
        END AS cost_range
    FROM gold.[gold.dim_products]
)
SELECT
    cost_range,
    COUNT(product_key) AS total_products
FROM product_segmentation
GROUP BY cost_range
ORDER BY total_products DESC;

-- 3. Review customer spending and lifespan
SELECT
    c.customer_key,
    SUM(f.sales_amount) AS total_spending,
    MIN(f.order_date) AS first_order,
    MAX(f.order_date) AS last_order,
    DATEDIFF(MONTH, MIN(f.order_date), MAX(f.order_date)) AS life_span
FROM gold.[gold.fact_sales] AS f
LEFT JOIN gold.[gold.dim_customers] AS c
    ON f.customer_key = c.customer_key
GROUP BY c.customer_key
ORDER BY life_span DESC;

-- 4. Segment customers and count customers in each segment
-- VIP: at least 12 months of history and spending above 5,000
-- REGULAR: at least 12 months of history and spending 5,000 or less
-- NEW: history of less than 12 months
WITH customer_spending AS
(
    SELECT
        c.customer_key,
        SUM(f.sales_amount) AS total_spending,
        MIN(f.order_date) AS first_order,
        MAX(f.order_date) AS last_order,
        DATEDIFF(MONTH, MIN(f.order_date), MAX(f.order_date)) AS life_span
    FROM gold.[gold.fact_sales] AS f
    LEFT JOIN gold.[gold.dim_customers] AS c
        ON f.customer_key = c.customer_key
    GROUP BY c.customer_key
),
customer_segments AS
(
    SELECT
        customer_key,
        CASE
            WHEN life_span >= 12 AND total_spending > 5000 THEN 'VIP'
            WHEN life_span >= 12 AND total_spending <= 5000 THEN 'REGULAR'
            ELSE 'NEW'
        END AS customer_segment
    FROM customer_spending
)
SELECT
    customer_segment,
    COUNT(customer_key) AS total_customers
FROM customer_segments
GROUP BY customer_segment
ORDER BY total_customers DESC;
