USE ecommerce_db;

-- 1. Verify total imported records
SELECT COUNT(*) AS total_records FROM cleaned_superstore;

-- 2. Overall Business Performance (Total Sales, Total Profit, and Profit Margin)
SELECT 
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) AS overall_profit_margin_pct
FROM cleaned_superstore;

-- 3. Regional Sales and Profitability Analysis
SELECT 
    Region,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) AS profit_margin_pct
FROM cleaned_superstore
GROUP BY Region
ORDER BY total_profit DESC;

-- 4. Sub-Category Performance & Discount Impact (Identifying Loss-Making Products)
SELECT 
    Category,
    `Sub-Category`,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit,
    ROUND(AVG(Discount) * 100, 2) AS avg_discount_pct
FROM cleaned_superstore
GROUP BY Category, `Sub-Category`
ORDER BY total_profit ASC;

-- 5. Top 3 Customers in Each Segment (Using CTE and Window Function)
WITH CustomerRanking AS (
    SELECT 
        Segment,
        `Customer Name`,
        ROUND(SUM(Sales), 2) AS total_spent,
        DENSE_RANK() OVER (PARTITION BY Segment ORDER BY SUM(Sales) DESC) AS sales_rank
    FROM cleaned_superstore
    GROUP BY Segment, `Customer Name`
)
SELECT * FROM CustomerRanking
WHERE sales_rank <= 3;

-- 6. Year-over-Year (YoY) Sales Growth Analysis (Using LAG Window Function)
WITH YearlySales AS (
    SELECT 
        `Order Year` AS order_year,
        ROUND(SUM(Sales), 2) AS current_year_sales,
        ROUND(SUM(Profit), 2) AS current_year_profit
    FROM cleaned_superstore
    GROUP BY `Order Year`
)
SELECT 
    order_year,
    current_year_sales,
    LAG(current_year_sales) OVER (ORDER BY order_year) AS previous_year_sales,
    ROUND(((current_year_sales - LAG(current_year_sales) OVER (ORDER BY order_year)) / 
            LAG(current_year_sales) OVER (ORDER BY order_year)) * 100, 2) AS yoy_growth_pct
FROM YearlySales;
