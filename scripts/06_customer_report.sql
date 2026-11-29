/*
PROJECT: SQL ADVANCED DATA ANALYTICS
MODULE 06: CUSTOMER REPORT
PURPOSE: Create a reusable customer-level analytical reporting view.
SOURCE TABLES:
    gold.[gold.fact_sales]
    gold.[gold.dim_customers]
OUTPUT VIEW:
    gold.report_customers
*/

GO
CREATE OR ALTER VIEW gold.report_customers AS
WITH base_query AS
(
    -- Retrieve core sales and customer columns
    SELECT
        f.order_number,
        f.product_key,
        f.order_date,
        f.sales_amount,
        f.quantity,
        c.customer_key,
        c.customer_number,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        DATEDIFF(YEAR, c.birthdate, GETDATE()) AS age
    FROM gold.[gold.fact_sales] AS f
    LEFT JOIN gold.[gold.dim_customers] AS c
        ON c.customer_key = f.customer_key
    WHERE f.order_date IS NOT NULL
),
customer_aggregations AS
(
    -- Summarize key metrics at customer level
    SELECT
        customer_key,
        customer_number,
        customer_name,
        age,
        COUNT(DISTINCT order_number) AS total_orders,
        SUM(sales_amount) AS total_sales,
        SUM(quantity) AS total_quantity,
        COUNT(product_key) AS total_products,
        MAX(order_date) AS last_order_date,
        DATEDIFF(MONTH, MIN(order_date), MAX(order_date)) AS life_span
    FROM base_query
    GROUP BY
        customer_key,
        customer_number,
        customer_name,
        age
)
SELECT
    customer_key,
    customer_number,
    customer_name,
    age,
    CASE
        WHEN age < 20 THEN 'under 20'
        WHEN age BETWEEN 20 AND 29 THEN '20-29'
        WHEN age BETWEEN 30 AND 39 THEN '30-39'
        WHEN age BETWEEN 40 AND 49 THEN '40-49'
        ELSE '50 and above'
    END AS age_group,
    CASE
        WHEN life_span >= 12 AND total_sales > 5000 THEN 'VIP'
        WHEN life_span >= 12 AND total_sales <= 5000 THEN 'REGULAR'
        ELSE 'NEW'
    END AS customer_segment,
    last_order_date,
    DATEDIFF(MONTH, last_order_date, GETDATE()) AS recency,
    total_orders,
    total_sales,
    total_quantity,
    total_products,
    life_span,
    CASE
        WHEN total_orders = 0 THEN 0
        ELSE CAST(total_sales AS DECIMAL(18, 2)) / NULLIF(total_orders, 0)
    END AS avg_order_value,
    CASE
        WHEN life_span = 0 THEN CAST(total_sales AS DECIMAL(18, 2))
        ELSE CAST(total_sales AS DECIMAL(18, 2)) / NULLIF(life_span, 0)
    END AS avg_monthly_spend
FROM customer_aggregations;
GO

-- Preview the customer report
SELECT *
FROM gold.report_customers;
