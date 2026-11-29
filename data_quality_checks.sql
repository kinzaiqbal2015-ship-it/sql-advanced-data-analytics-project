/*
PROJECT: SQL ADVANCED DATA ANALYTICS
FILE: data_quality_checks.sql
PURPOSE:
  Diagnostic checks for the source tables used by the analytics project.

IMPORTANT:
  The source project references objects as gold.[gold.fact_sales],
  gold.[gold.dim_customers], and gold.[gold.dim_products].
  This script preserves those exact object references. Confirm that
  these are the real schema/table names in your SQL Server database.

  These checks report potential issues; they do not modify source data.
*/

------------------------------------------------------------
-- 1. TABLE ROW COUNTS
------------------------------------------------------------
SELECT 'fact_sales' AS table_name, COUNT_BIG(*) AS row_count
FROM gold.[gold.fact_sales]
UNION ALL
SELECT 'dim_customers', COUNT_BIG(*)
FROM gold.[gold.dim_customers]
UNION ALL
SELECT 'dim_products', COUNT_BIG(*)
FROM gold.[gold.dim_products];

------------------------------------------------------------
-- 2. NULL CHECKS: IMPORTANT FACT SALES FIELDS
------------------------------------------------------------
SELECT
    COUNT_BIG(*) AS total_rows,
    SUM(CASE WHEN order_number IS NULL THEN 1 ELSE 0 END) AS null_order_number,
    SUM(CASE WHEN order_date IS NULL THEN 1 ELSE 0 END) AS null_order_date,
    SUM(CASE WHEN customer_key IS NULL THEN 1 ELSE 0 END) AS null_customer_key,
    SUM(CASE WHEN product_key IS NULL THEN 1 ELSE 0 END) AS null_product_key,
    SUM(CASE WHEN sales_amount IS NULL THEN 1 ELSE 0 END) AS null_sales_amount,
    SUM(CASE WHEN quantity IS NULL THEN 1 ELSE 0 END) AS null_quantity
FROM gold.[gold.fact_sales];

------------------------------------------------------------
-- 3. DUPLICATE ORDER NUMBER DIAGNOSTIC
-- Multiple rows per order may be valid in a line-item fact table.
------------------------------------------------------------
SELECT
    order_number,
    COUNT_BIG(*) AS rows_per_order
FROM gold.[gold.fact_sales]
WHERE order_number IS NOT NULL
GROUP BY order_number
HAVING COUNT_BIG(*) > 1
ORDER BY rows_per_order DESC;

------------------------------------------------------------
-- 4. ORPHAN CUSTOMER KEYS
------------------------------------------------------------
SELECT
    f.customer_key,
    COUNT_BIG(*) AS affected_sales_rows
FROM gold.[gold.fact_sales] AS f
LEFT JOIN gold.[gold.dim_customers] AS c
    ON f.customer_key = c.customer_key
WHERE f.customer_key IS NOT NULL
  AND c.customer_key IS NULL
GROUP BY f.customer_key
ORDER BY affected_sales_rows DESC;

------------------------------------------------------------
-- 5. ORPHAN PRODUCT KEYS
------------------------------------------------------------
SELECT
    f.product_key,
    COUNT_BIG(*) AS affected_sales_rows
FROM gold.[gold.fact_sales] AS f
LEFT JOIN gold.[gold.dim_products] AS p
    ON f.product_key = p.product_key
WHERE f.product_key IS NOT NULL
  AND p.product_key IS NULL
GROUP BY f.product_key
ORDER BY affected_sales_rows DESC;

------------------------------------------------------------
-- 6. INVALID OR UNUSUAL SALES MEASURES
------------------------------------------------------------
SELECT *
FROM gold.[gold.fact_sales]
WHERE sales_amount < 0
   OR quantity < 0;

------------------------------------------------------------
-- 7. NULL CHECKS: CUSTOMER DIMENSION
------------------------------------------------------------
SELECT
    COUNT_BIG(*) AS total_customers,
    SUM(CASE WHEN customer_key IS NULL THEN 1 ELSE 0 END) AS null_customer_key,
    SUM(CASE WHEN customer_number IS NULL THEN 1 ELSE 0 END) AS null_customer_number,
    SUM(CASE WHEN first_name IS NULL THEN 1 ELSE 0 END) AS null_first_name,
    SUM(CASE WHEN last_name IS NULL THEN 1 ELSE 0 END) AS null_last_name,
    SUM(CASE WHEN birthdate IS NULL THEN 1 ELSE 0 END) AS null_birthdate
FROM gold.[gold.dim_customers];

------------------------------------------------------------
-- 8. DUPLICATE CUSTOMER KEYS
------------------------------------------------------------
SELECT
    customer_key,
    COUNT_BIG(*) AS duplicate_count
FROM gold.[gold.dim_customers]
WHERE customer_key IS NOT NULL
GROUP BY customer_key
HAVING COUNT_BIG(*) > 1;

------------------------------------------------------------
-- 9. NULL CHECKS: PRODUCT DIMENSION
------------------------------------------------------------
SELECT
    COUNT_BIG(*) AS total_products,
    SUM(CASE WHEN product_key IS NULL THEN 1 ELSE 0 END) AS null_product_key,
    SUM(CASE WHEN product_name IS NULL THEN 1 ELSE 0 END) AS null_product_name,
    SUM(CASE WHEN category IS NULL THEN 1 ELSE 0 END) AS null_category,
    SUM(CASE WHEN cost IS NULL THEN 1 ELSE 0 END) AS null_cost
FROM gold.[gold.dim_products];

------------------------------------------------------------
-- 10. DUPLICATE PRODUCT KEYS
------------------------------------------------------------
SELECT
    product_key,
    COUNT_BIG(*) AS duplicate_count
FROM gold.[gold.dim_products]
WHERE product_key IS NOT NULL
GROUP BY product_key
HAVING COUNT_BIG(*) > 1;

------------------------------------------------------------
-- 11. NEGATIVE PRODUCT COSTS
------------------------------------------------------------
SELECT *
FROM gold.[gold.dim_products]
WHERE cost < 0;

------------------------------------------------------------
-- 12. REPORT VIEW EXISTENCE
------------------------------------------------------------
SELECT
    s.name AS schema_name,
    v.name AS view_name
FROM sys.views AS v
INNER JOIN sys.schemas AS s
    ON v.schema_id = s.schema_id
WHERE s.name = 'gold'
  AND v.name IN ('report_customers', 'report_products')
ORDER BY v.name;

------------------------------------------------------------
-- 13. REPORT VIEW ROW COUNTS
-- Run after the two report views have been created successfully.
------------------------------------------------------------
IF OBJECT_ID(N'gold.report_customers', N'V') IS NOT NULL
BEGIN
    SELECT COUNT_BIG(*) AS customer_report_rows
    FROM gold.report_customers;
END
ELSE
BEGIN
    PRINT 'gold.report_customers does not exist. Run the report creation section first.';
END;

IF OBJECT_ID(N'gold.report_products', N'V') IS NOT NULL
BEGIN
    SELECT COUNT_BIG(*) AS product_report_rows
    FROM gold.report_products;
END
ELSE
BEGIN
    PRINT 'gold.report_products does not exist. Run the report creation section first.';
END;
