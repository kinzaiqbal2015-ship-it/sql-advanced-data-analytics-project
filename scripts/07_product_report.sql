/*
PROJECT: SQL ADVANCED DATA ANALYTICS
MODULE 07: PRODUCT REPORT
PURPOSE: Create a reusable product-level analytical reporting view.
SOURCE TABLES:
    gold.[gold.fact_sales]
    gold.[gold.dim_products]
OUTPUT VIEW:
    gold.report_products
*/

GO
CREATE OR ALTER VIEW gold.report_products AS
WITH base_query AS
(
    -- Retrieve core sales and product columns
    SELECT
        f.order_number,
        f.order_date,
        f.customer_key,
        f.sales_amount,
        f.quantity,
        p.product_key,
        p.product_name,
        p.category,
        p.subcategory,
        p.cost
    FROM gold.[gold.fact_sales] AS f
    LEFT JOIN gold.[gold.dim_products] AS p
        ON f.product_key = p.product_key
    WHERE f.order_date IS NOT NULL
),
product_calculations AS
(
    -- Summarize key metrics at product level
    SELECT
        product_key,
        product_name,
        category,
        subcategory,
        cost,
        DATEDIFF(MONTH, MIN(order_date), MAX(order_date)) AS life_span,
        MAX(order_date) AS last_sale_date,
        COUNT(DISTINCT order_number) AS total_orders,
        COUNT(DISTINCT customer_key) AS total_customers,
        SUM(sales_amount) AS total_sales,
        SUM(quantity) AS total_quantity,
        ROUND(
            AVG(CAST(sales_amount AS FLOAT) / NULLIF(quantity, 0)),
            1
        ) AS avg_selling_price
    FROM base_query
    GROUP BY
        product_key,
        product_name,
        category,
        subcategory,
        cost
),
product_aggregations AS
(
    SELECT
        product_key,
        product_name,
        category,
        subcategory,
        cost,
        last_sale_date,
        DATEDIFF(MONTH, last_sale_date, GETDATE()) AS recency_in_months,
        CASE
            WHEN total_sales > 50000 THEN 'high_performer'
            WHEN total_sales >= 10000 THEN 'mid_range'
            ELSE 'low_performer'
        END AS product_segment,
        life_span,
        total_orders,
        total_customers,
        total_sales,
        total_quantity,
        avg_selling_price,
        CASE
            WHEN total_orders = 0 THEN 0
            ELSE CAST(total_sales AS DECIMAL(18, 2)) / NULLIF(total_orders, 0)
        END AS avg_order_revenue,
        CASE
            WHEN life_span = 0 THEN CAST(total_sales AS DECIMAL(18, 2))
            ELSE CAST(total_sales AS DECIMAL(18, 2)) / NULLIF(life_span, 0)
        END AS avg_monthly_revenue
    FROM product_calculations
)
SELECT *
FROM product_aggregations;
GO

-- Preview the product report
SELECT *
FROM gold.report_products;
