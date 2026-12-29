CREATE DATABASE Ecommerce_Customer_Analytics_Project;
USE Ecommerce_Customer_Analytics_Project;

-- Data Exploration

SELECT *
FROM ecommerce_sales;

SELECT COUNT(*) AS total_transactions
FROM ecommerce_sales;

SELECT COUNT(DISTINCT customer_id) AS total_customers
FROM ecommerce_sales;

SELECT MIN(sale_date) AS first_sale_date,
       MAX(sale_date) AS last_sale_date
FROM ecommerce_sales;


-- 1. Overall Sales KPIs

SELECT
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT customer_id) AS total_customers,
    SUM(quantity) AS total_units_sold,
    ROUND(SUM(total_sale), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(total_sale), 2) AS average_transaction_value,
    ROUND(AVG(profit_margin_pct), 2) AS average_profit_margin
FROM ecommerce_sales;


-- 2. Monthly Sales Performance

SELECT
    year,
    month,
    month_name,
    COUNT(*) AS total_transactions,
    ROUND(SUM(total_sale), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit
FROM ecommerce_sales
GROUP BY year, month, month_name
ORDER BY year, month;


-- 3. Sales by Category

SELECT
    category,
    COUNT(*) AS total_transactions,
    SUM(quantity) AS total_units_sold,
    ROUND(SUM(total_sale), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(profit_margin_pct), 2) AS average_profit_margin
FROM ecommerce_sales
GROUP BY category
ORDER BY total_revenue DESC;


-- 4. Category Contribution to Revenue

SELECT
    category,
    ROUND(SUM(total_sale), 2) AS category_revenue,
    ROUND(
        SUM(total_sale) /
        (SELECT SUM(total_sale)
         FROM ecommerce_sales) * 100,
        2
    ) AS revenue_percentage
FROM ecommerce_sales
GROUP BY category
ORDER BY category_revenue DESC;


-- 5. Top Customers by Revenue

SELECT
    customer_id,
    COUNT(*) AS total_transactions,
    SUM(quantity) AS total_units,
    ROUND(SUM(total_sale), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit
FROM ecommerce_sales
GROUP BY customer_id
ORDER BY total_revenue DESC
LIMIT 10;


-- 6. Customer Purchase Frequency

SELECT
    customer_id,
    COUNT(*) AS number_of_transactions,
    ROUND(SUM(total_sale), 2) AS total_revenue
FROM ecommerce_sales
GROUP BY customer_id
ORDER BY number_of_transactions DESC;


-- 7. One-Time vs Repeat Customers

SELECT
    customer_type,
    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(*) AS total_transactions,
    ROUND(SUM(total_sale), 2) AS total_revenue,
    ROUND(AVG(total_sale), 2) AS average_transaction_value
FROM ecommerce_sales
GROUP BY customer_type;


-- 8. Customer Revenue Segmentation

SELECT
    CASE
        WHEN total_revenue >= 10000 THEN 'High Value'
        WHEN total_revenue >= 5000 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_segment,
    COUNT(*) AS total_customers,
    ROUND(SUM(total_revenue), 2) AS segment_revenue
FROM (
    SELECT
        customer_id,
        SUM(total_sale) AS total_revenue
    FROM ecommerce_sales
    GROUP BY customer_id
) AS customer_summary
GROUP BY customer_segment
ORDER BY segment_revenue DESC;


-- 9. Sales by Age Group

SELECT
    age_group,
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT customer_id) AS total_customers,
    ROUND(SUM(total_sale), 2) AS total_revenue,
    ROUND(AVG(total_sale), 2) AS average_transaction_value
FROM ecommerce_sales
GROUP BY age_group
ORDER BY total_revenue DESC;


-- 10. Sales by Gender

SELECT
    gender,
    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(*) AS total_transactions,
    ROUND(SUM(total_sale), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit
FROM ecommerce_sales
GROUP BY gender
ORDER BY total_revenue DESC;


-- 11. Most Profitable Categories

SELECT
    category,
    ROUND(SUM(total_sale), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(profit_margin_pct), 2) AS average_profit_margin
FROM ecommerce_sales
GROUP BY category
ORDER BY total_profit DESC;


-- 12. Sales by Time of Day

SELECT
    sales_period,
    COUNT(*) AS total_transactions,
    ROUND(SUM(total_sale), 2) AS total_revenue,
    ROUND(AVG(total_sale), 2) AS average_transaction_value
FROM ecommerce_sales
GROUP BY sales_period
ORDER BY total_revenue DESC;


-- 13. Month-over-Month Revenue Growth

WITH monthly_sales AS (
    SELECT
        year,
        month,
        month_name,
        SUM(total_sale) AS revenue
    FROM ecommerce_sales
    GROUP BY year, month, month_name
)

SELECT
    year,
    month,
    month_name,
    ROUND(revenue, 2) AS revenue,
    ROUND(
        LAG(revenue) OVER (
            ORDER BY year, month
        ),
        2
    ) AS previous_month_revenue,
    ROUND(
        (
            revenue -
            LAG(revenue) OVER (
                ORDER BY year, month
            )
        )
        /
        LAG(revenue) OVER (
            ORDER BY year, month
        ) * 100,
        2
    ) AS revenue_growth_pct
FROM monthly_sales
ORDER BY year, month;


-- 14. Top Category Each Month

WITH monthly_category_sales AS (
    SELECT
        year,
        month,
        month_name,
        category,
        SUM(total_sale) AS revenue
    FROM ecommerce_sales
    GROUP BY year, month, month_name, category
),
ranked_categories AS (
    SELECT
        year,
        month,
        month_name,
        category,
        revenue,
        RANK() OVER (
            PARTITION BY year, month
            ORDER BY revenue DESC
        ) AS category_rank
    FROM monthly_category_sales
)

SELECT
    year,
    month,
    month_name,
    category,
    ROUND(revenue, 2) AS revenue
FROM ranked_categories
WHERE category_rank = 1
ORDER BY year, month;


-- 15. Customer Revenue Ranking

SELECT
    customer_id,
    ROUND(SUM(total_sale), 2) AS total_revenue,
    RANK() OVER (
        ORDER BY SUM(total_sale) DESC
    ) AS customer_rank
FROM ecommerce_sales
GROUP BY customer_id
ORDER BY customer_rank;
