USE pharma_analytics;

-- =====================================================
-- 06_ADVANCED_SQL_INSIGHTS.SQL
-- Executive-Level Business Analysis
-- =====================================================

-- =====================================================
-- 1. Pareto (80/20) Customer Analysis
-- =====================================================

WITH customer_sales AS (
    SELECT
        c.customer_name,
        SUM(f.Sales) AS Revenue
    FROM fact_sales f
    JOIN dim_customer c
        ON f.customer_id = c.customer_id
    GROUP BY c.customer_name
)
SELECT
    customer_name,
    Revenue,
    ROUND(
        100 * SUM(Revenue) OVER (ORDER BY Revenue DESC)
        / SUM(Revenue) OVER (),
        2
    ) AS Cumulative_Percentage
FROM customer_sales
ORDER BY Revenue DESC;


-- =====================================================
-- 2. ABC Customer Classification
-- =====================================================

WITH customer_sales AS (
    SELECT
        c.customer_name,
        SUM(f.Sales) AS Revenue
    FROM fact_sales f
    JOIN dim_customer c
        ON f.customer_id = c.customer_id
    GROUP BY c.customer_name
)
SELECT
    customer_name,
    Revenue,
    CASE
        WHEN Revenue >= 100000 THEN 'A'
        WHEN Revenue >= 50000 THEN 'B'
        ELSE 'C'
    END AS Customer_Class
FROM customer_sales
ORDER BY Revenue DESC;


-- =====================================================
-- 3. Sales Return Analysis
-- =====================================================

SELECT
    COUNT(*) AS Return_Transactions,
    ROUND(SUM(Sales),2) AS Return_Value
FROM fact_sales
WHERE Sales < 0;


-- =====================================================
-- 4. Revenue from Top 20% Customers
-- =====================================================

WITH customer_sales AS (
    SELECT
        c.customer_name,
        SUM(f.Sales) AS Revenue,
        NTILE(5) OVER (ORDER BY SUM(f.Sales) DESC) AS grp
    FROM fact_sales f
    JOIN dim_customer c
        ON f.customer_id = c.customer_id
    GROUP BY c.customer_name
)
SELECT
    ROUND(SUM(Revenue),2) AS Top20_Revenue
FROM customer_sales
WHERE grp = 1;


-- =====================================================
-- 5. Best City in Each Country
-- =====================================================

SELECT *
FROM (
    SELECT
        l.Country,
        l.City,
        SUM(f.Sales) AS Revenue,
        ROW_NUMBER() OVER (
            PARTITION BY l.Country
            ORDER BY SUM(f.Sales) DESC
        ) AS rn
    FROM fact_sales f
    JOIN dim_location l
        ON f.location_id = l.location_id
    GROUP BY l.Country, l.City
) ranked
WHERE rn = 1;


-- =====================================================
-- 6. Highest Growth Year
-- =====================================================

WITH yearly_sales AS (
    SELECT
        d.Year,
        SUM(f.Sales) AS Revenue
    FROM fact_sales f
    JOIN dim_date d
        ON f.date_id = d.date_id
    GROUP BY d.Year
)
SELECT
    Year,
    Revenue,
    Revenue - LAG(Revenue) OVER (ORDER BY Year) AS Growth
FROM yearly_sales;


-- =====================================================
-- 7. Seasonal Sales Pattern
-- =====================================================

SELECT
    Month,
    ROUND(AVG(Sales),2) AS Avg_Sales
FROM fact_sales f
JOIN dim_date d
    ON f.date_id = d.date_id
GROUP BY Month
ORDER BY Month;


-- =====================================================
-- 8. Sales Rep Performance vs Company Average
-- =====================================================

WITH rep_sales AS (
    SELECT
        r.sales_rep_name,
        SUM(f.Sales) AS Revenue
    FROM fact_sales f
    JOIN dim_sales_rep r
        ON f.sales_rep_id = r.sales_rep_id
    GROUP BY r.sales_rep_name
)
SELECT *,
CASE
    WHEN Revenue >
        (SELECT AVG(Revenue) FROM rep_sales)
    THEN 'Above Average'
    ELSE 'Below Average'
END AS Performance_Status
FROM rep_sales;


-- =====================================================
-- 9. Revenue Share by Product Class
-- =====================================================

SELECT
    p.`Product Class`,
    ROUND(SUM(f.Sales),2) AS Revenue,
    ROUND(
        100 * SUM(f.Sales)
        / SUM(SUM(f.Sales)) OVER (),
        2
    ) AS Revenue_Share
FROM fact_sales f
JOIN dim_product_class p
    ON f.product_id = p.product_id
GROUP BY p.`Product Class`
ORDER BY Revenue DESC;


-- =====================================================
-- 10. Executive KPI Summary
-- =====================================================

SELECT
    ROUND(SUM(Sales),2) AS Total_Revenue,
    SUM(Quantity) AS Total_Quantity,
    ROUND(AVG(Price),2) AS Average_Price,
    COUNT(DISTINCT Distributor) AS Total_Distributors
FROM fact_sales;productproduct