# sql-advanced-data-analytics-project
Advanced SQL Server analytics project covering sales trends, cumulative analysis, product performance, customer segmentation, and business reporting using CTEs, window functions, and SQL views.
# SQL Advanced Data Analytics

A Microsoft SQL Server project focused on exploring sales performance, identifying customer and product trends, segmenting business data, and building reusable analytical reporting views.

## Project Overview

This project uses a dimensional sales model to transform transactional data into business-oriented insights. It demonstrates how SQL can be used not only to retrieve data, but also to analyze performance over time, compare results, understand contribution to total sales, segment customers and products, and prepare reporting views.

## Repository Structure

```text
sql-advanced-data-analytics/
├── README.md
├── sql/
│   ├── advanced_data_analytics.sql
│   └── data_quality_checks.sql
└── docs/
    └── DATA_DICTIONARY_AND_VALIDATION.md
```

## Dataset and Data Model

The analysis references three tables in the `gold` layer:

| Table | Role in the analysis |
|---|---|
| `gold.[gold.fact_sales]` | Sales transactions, order dates, sales amounts, quantities, customer keys and product keys |
| `gold.[gold.dim_customers]` | Customer attributes such as names, birthdates, and customer identifiers |
| `gold.[gold.dim_products]` | Product attributes such as product names, categories, subcategories, and costs |

**Important:** The SQL supplied for this project uses object names such as `gold.[gold.fact_sales]`. In SQL Server, this means a table named `gold.fact_sales` inside the `gold` schema. Confirm that this is the actual naming convention in your database. If the real table is `fact_sales` in schema `gold`, the correct two-part reference is `[gold].[fact_sales]`; update all scripts consistently.

## Project Objectives

- Analyze monthly and yearly sales trends.
- Measure cumulative sales and moving average prices.
- Compare yearly product sales against historical averages and prior-year performance.
- Calculate category contribution to overall sales.
- Group products into cost ranges.
- Segment customers according to purchase history and spending.
- Create reusable customer-level and product-level reporting views.
- Validate key data quality conditions before relying on analytical results.

## Analysis Modules

### 1. Change Over Time

Aggregates sales by year and month using `YEAR()`, `MONTH()`, and `DATETRUNC()`. Metrics include total sales, distinct customers, and total quantity. This analysis helps reveal sales trends and changes in customer activity over time.

### 2. Cumulative Analysis

Uses a monthly sales aggregation and a windowed `SUM() OVER (ORDER BY ...)` to calculate cumulative sales. A second analysis calculates yearly sales and a moving average of product price.

### 3. Performance Analysis

Builds yearly product sales and compares each product's current-year sales with:
- Its average yearly sales across the available period.
- Its previous year's sales, using `LAG()`.

The output classifies performance as above/below average and identifies increases or decreases from the previous year.

### 4. Part-to-Whole Analysis

Aggregates sales by product category and calculates each category's percentage contribution to total sales. This helps identify which categories contribute most to overall revenue.

### 5. Data Segmentation

- **Product cost bands:** `0–100`, `100–500`, `500–1000`, and `above 1000`.
- **Customer segments:** VIP, Regular, and New, based on the project rules below.

| Segment | Rule in the supplied SQL |
|---|---|
| VIP | Customer lifespan is at least 12 months and total spending is greater than 5,000 |
| Regular | Customer lifespan is at least 12 months and total spending is 5,000 or less |
| New | Customer lifespan is less than 12 months |

These thresholds are business rules used in this project and can be adjusted to suit the business.

### 6. Customer Report

Creates `gold.report_customers`, a customer-level view containing customer identifiers and name, age and age group, customer segment, last order date, recency, order count, total sales, total quantity, product count, customer lifespan, average order value, and average monthly spend.

### 7. Product Report

Creates `gold.report_products`, a product-level view containing product details, category and subcategory, cost, last sale date, recency, product performance segment, lifespan, orders, customers, sales, quantity, average selling price, average order revenue, and average monthly revenue.

## SQL Skills Demonstrated

- Aggregations: `SUM()`, `AVG()`, `COUNT()`, `COUNT(DISTINCT)`
- Date functions: `YEAR()`, `MONTH()`, `DATETRUNC()`, `DATEDIFF()`, `GETDATE()`
- Conditional logic: `CASE`
- Joins: `LEFT JOIN`
- Common Table Expressions (CTEs)
- Subqueries
- Window functions: `SUM() OVER`, `AVG() OVER`, `LAG() OVER`
- Type conversion and null handling: `CAST()`, `NULLIF()`
- String functions: `CONCAT()`
- Views: `CREATE VIEW`, `CREATE OR ALTER VIEW`
