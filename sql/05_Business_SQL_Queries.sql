USE pharma_analytics;

-- =====================================================
-- PART 1 : EXECUTIVE KPI DASHBOARD
-- =====================================================

-- =====================================================
-- Q1. Total Sales Revenue
-- =====================================================

SELECT
    ROUND(SUM(Sales), 2) AS Total_Revenue
FROM fact_sales;


-- =====================================================
-- Q2. Total Quantity Sold
-- =====================================================

SELECT
    SUM(Quantity) AS Total_Quantity
FROM fact_sales;


-- =====================================================
-- Q3. Average Selling Price
-- =====================================================

SELECT
    ROUND(AVG(Price),2) AS Average_Selling_Price
FROM fact_sales;


-- =====================================================
-- Q4. Total Customers
-- =====================================================

SELECT
    COUNT(*) AS Total_Customers
FROM dim_customer;


-- =====================================================
-- Q5. Total Distributors
-- =====================================================

SELECT
    COUNT(DISTINCT Distributor) AS Total_Distributors
FROM fact_sales;


-- =====================================================
-- Q6. Revenue by Country
-- =====================================================

SELECT
    l.Country,
    ROUND(SUM(f.Sales),2) AS Revenue
FROM fact_sales f
JOIN dim_location l
ON f.location_id=l.location_id
GROUP BY l.Country
ORDER BY Revenue DESC;


-- =====================================================
-- Q7. Revenue by City
-- =====================================================

SELECT
    l.City,
    ROUND(SUM(f.Sales),2) AS Revenue
FROM fact_sales f
JOIN dim_location l
ON f.location_id=l.location_id
GROUP BY l.City
ORDER BY Revenue DESC;


-- =====================================================
-- Q8. Revenue by Product Class
-- =====================================================

SELECT
    p.`Product Class`,
    ROUND(SUM(f.Sales),2) AS Revenue
FROM fact_sales f
JOIN dim_product_class p
ON f.product_id=p.product_id
GROUP BY p.`Product Class`
ORDER BY Revenue DESC;


-- =====================================================
-- Q9. Revenue by Sales Team
-- =====================================================

SELECT
    r.sales_team,
    ROUND(SUM(f.Sales),2) AS Revenue
FROM fact_sales f
JOIN dim_sales_rep r
ON f.sales_rep_id=r.sales_rep_id
GROUP BY r.sales_team
ORDER BY Revenue DESC;


-- =====================================================
-- Q10. Revenue by Manager
-- =====================================================

SELECT
    m.Manager,
    ROUND(SUM(f.Sales),2) AS Revenue
FROM fact_sales f
JOIN dim_sales_rep r
ON f.sales_rep_id=r.sales_rep_id
JOIN dim_manager m
ON r.Manager=m.Manager
GROUP BY m.Manager
ORDER BY Revenue DESC;




USE pharma_analytics;

-- =====================================================
-- PART 2 : CUSTOMER ANALYTICS (Q11-Q20)
-- =====================================================

-- Q11. Top 10 Customers by Revenue
SELECT c.customer_name,
       ROUND(SUM(f.Sales),2) AS Revenue
FROM fact_sales f
JOIN dim_customer c
ON f.customer_id = c.customer_id
GROUP BY c.customer_name
ORDER BY Revenue DESC
LIMIT 10;


-- Q12. Top 10 Customers by Quantity
SELECT c.customer_name,
       SUM(f.Quantity) AS Total_Quantity
FROM fact_sales f
JOIN dim_customer c
ON f.customer_id = c.customer_id
GROUP BY c.customer_name
ORDER BY Total_Quantity DESC
LIMIT 10;


-- Q13. Customer Revenue Contribution Percentage
SELECT c.customer_name,
       ROUND(SUM(f.Sales),2) AS Revenue,
       ROUND(
           (SUM(f.Sales) /
           (SELECT SUM(Sales) FROM fact_sales))*100,
           2
       ) AS Contribution_Percentage
FROM fact_sales f
JOIN dim_customer c
ON f.customer_id = c.customer_id
GROUP BY c.customer_name
ORDER BY Revenue DESC;


-- Q14. Revenue by Channel
SELECT c.Channel,
       ROUND(SUM(f.Sales),2) AS Revenue
FROM fact_sales f
JOIN dim_customer c
ON f.customer_id = c.customer_id
GROUP BY c.Channel
ORDER BY Revenue DESC;


-- Q15. Revenue by Sub-channel
SELECT c.sub_channel,
       ROUND(SUM(f.Sales),2) AS Revenue
FROM fact_sales f
JOIN dim_customer c
ON f.customer_id = c.customer_id
GROUP BY c.sub_channel
ORDER BY Revenue DESC;


-- Q16. Average Revenue per Customer
SELECT c.customer_name,
       ROUND(AVG(f.Sales),2) AS Avg_Revenue
FROM fact_sales f
JOIN dim_customer c
ON f.customer_id = c.customer_id
GROUP BY c.customer_name
ORDER BY Avg_Revenue DESC;


-- Q17. Customers with Negative Sales
SELECT c.customer_name,
       ROUND(SUM(f.Sales),2) AS Revenue
FROM fact_sales f
JOIN dim_customer c
ON f.customer_id = c.customer_id
GROUP BY c.customer_name
HAVING SUM(f.Sales) < 0
ORDER BY Revenue;


-- Q18. Customer Ranking
SELECT c.customer_name,
       ROUND(SUM(f.Sales),2) AS Revenue,
       RANK() OVER(ORDER BY SUM(f.Sales) DESC) AS Customer_Rank
FROM fact_sales f
JOIN dim_customer c
ON f.customer_id = c.customer_id
GROUP BY c.customer_name;


-- Q19. Customers Above Average Revenue
WITH customer_sales AS
(
    SELECT c.customer_name,
           SUM(f.Sales) AS Revenue
    FROM fact_sales f
    JOIN dim_customer c
    ON f.customer_id = c.customer_id
    GROUP BY c.customer_name
)
SELECT *
FROM customer_sales
WHERE Revenue >
(
    SELECT AVG(Revenue)
    FROM customer_sales
)
ORDER BY Revenue DESC;


-- Q20. Customer Classification
SELECT c.customer_name,
       SUM(f.Sales) AS Revenue,
       CASE
            WHEN SUM(f.Sales) >= 100000 THEN 'Platinum'
            WHEN SUM(f.Sales) >= 50000 THEN 'Gold'
            WHEN SUM(f.Sales) >= 20000 THEN 'Silver'
            ELSE 'Bronze'
       END AS Customer_Category
FROM fact_sales f
JOIN dim_customer c
ON f.customer_id = c.customer_id
GROUP BY c.customer_name
ORDER BY Revenue DESC;


USE pharma_analytics;

-- =====================================================
-- PART 3 : PRODUCT & SALES TEAM ANALYTICS (Q21-Q30)
-- =====================================================

-- Q21. Top 10 Products by Revenue
SELECT
    p.`Product Name`,
    ROUND(SUM(f.Sales),2) AS Revenue
FROM fact_sales f
JOIN dim_product_class p
ON f.product_id = p.product_id
GROUP BY p.`Product Name`
ORDER BY Revenue DESC
LIMIT 10;


-- Q22. Product Class Contribution Percentage
SELECT
    p.`Product Class`,
    ROUND(SUM(f.Sales),2) AS Revenue,
    ROUND(
        (SUM(f.Sales) / (SELECT SUM(Sales) FROM fact_sales)) * 100,
        2
    ) AS Contribution_Percentage
FROM fact_sales f
JOIN dim_product_class p
ON f.product_id = p.product_id
GROUP BY p.`Product Class`
ORDER BY Revenue DESC;


-- Q23. Highest Quantity Products
SELECT
    p.`Product Name`,
    SUM(f.Quantity) AS Total_Quantity
FROM fact_sales f
JOIN dim_product_class p
ON f.product_id = p.product_id
GROUP BY p.`Product Name`
ORDER BY Total_Quantity DESC
LIMIT 10;


-- Q24. Monthly Product Revenue
SELECT
    d.Year,
    d.Month,
    p.`Product Name`,
    ROUND(SUM(f.Sales),2) AS Revenue
FROM fact_sales f
JOIN dim_product_class p
ON f.product_id = p.product_id
JOIN dim_date d
ON f.date_id = d.date_id
GROUP BY
    d.Year,
    d.Month,
    p.`Product Name`
ORDER BY
    d.Year,
    d.Month,
    Revenue DESC;


-- Q25. Product Ranking
SELECT
    p.`Product Name`,
    SUM(f.Sales) AS Revenue,
    DENSE_RANK() OVER(
        ORDER BY SUM(f.Sales) DESC
    ) AS Product_Rank
FROM fact_sales f
JOIN dim_product_class p
ON f.product_id = p.product_id
GROUP BY p.`Product Name`;


-- Q26. Best Sales Representative
SELECT
    r.sales_rep_name,
    ROUND(SUM(f.Sales),2) AS Revenue
FROM fact_sales f
JOIN dim_sales_rep r
ON f.sales_rep_id = r.sales_rep_id
GROUP BY r.sales_rep_name
ORDER BY Revenue DESC;


-- Q27. Best Sales Team
SELECT
    r.sales_team,
    ROUND(SUM(f.Sales),2) AS Revenue
FROM fact_sales f
JOIN dim_sales_rep r
ON f.sales_rep_id = r.sales_rep_id
GROUP BY r.sales_team
ORDER BY Revenue DESC;


-- Q28. Manager Performance
SELECT
    m.Manager,
    ROUND(SUM(f.Sales),2) AS Revenue
FROM fact_sales f
JOIN dim_sales_rep r
ON f.sales_rep_id = r.sales_rep_id
JOIN dim_manager m
ON r.Manager = m.Manager
GROUP BY m.Manager
ORDER BY Revenue DESC;


-- Q29. Average Revenue per Sales Representative
SELECT
    r.sales_rep_name,
    ROUND(AVG(f.Sales),2) AS Avg_Revenue
FROM fact_sales f
JOIN dim_sales_rep r
ON f.sales_rep_id = r.sales_rep_id
GROUP BY r.sales_rep_name
ORDER BY Avg_Revenue DESC;


-- Q30. Sales Representative Ranking
SELECT
    r.sales_rep_name,
    SUM(f.Sales) AS Revenue,
    RANK() OVER(
        ORDER BY SUM(f.Sales) DESC
    ) AS SalesRep_Rank
FROM fact_sales f
JOIN dim_sales_rep r
ON f.sales_rep_id = r.sales_rep_id
GROUP BY r.sales_rep_name;


USE pharma_analytics;

-- =====================================================
-- PART 4 : ADVANCED ANALYTICS (Q31–Q40)
-- =====================================================

-- Q31. Monthly Revenue
SELECT
    d.Year,
    d.Month,
    ROUND(SUM(f.Sales), 2) AS Revenue
FROM fact_sales f
JOIN dim_date d
    ON f.date_id = d.date_id
GROUP BY d.Year, d.Month
ORDER BY d.Year, d.Month;


-- Q32. Quarterly Revenue
SELECT
    d.Year,
    CEIL(d.Month / 3) AS Quarter,
    ROUND(SUM(f.Sales), 2) AS Revenue
FROM fact_sales f
JOIN dim_date d
    ON f.date_id = d.date_id
GROUP BY d.Year, Quarter
ORDER BY d.Year, Quarter;


-- Q33. Yearly Revenue
SELECT
    d.Year,
    ROUND(SUM(f.Sales), 2) AS Revenue
FROM fact_sales f
JOIN dim_date d
    ON f.date_id = d.date_id
GROUP BY d.Year
ORDER BY d.Year;


-- Q34. Running Total Revenue
SELECT
    d.Year,
    d.Month,
    ROUND(SUM(f.Sales), 2) AS Monthly_Revenue,
    ROUND(
        SUM(SUM(f.Sales)) OVER (ORDER BY d.Year, d.Month),
        2
    ) AS Running_Total
FROM fact_sales f
JOIN dim_date d
    ON f.date_id = d.date_id
GROUP BY d.Year, d.Month
ORDER BY d.Year, d.Month;


-- Q35. Month-over-Month Growth
WITH monthly_sales AS
(
    SELECT
        d.Year,
        d.Month,
        SUM(f.Sales) AS Revenue
    FROM fact_sales f
    JOIN dim_date d
        ON f.date_id = d.date_id
    GROUP BY d.Year, d.Month
)
SELECT
    Year,
    Month,
    Revenue,
    Revenue - LAG(Revenue) OVER (ORDER BY Year, Month) AS Revenue_Change
FROM monthly_sales;


-- Q36. Year-over-Year Growth
WITH yearly_sales AS
(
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
    Revenue - LAG(Revenue) OVER (ORDER BY Year) AS YoY_Growth
FROM yearly_sales;


-- Q37. Top 3 Customers in Each Country
SELECT *
FROM
(
    SELECT
        l.Country,
        c.customer_name,
        SUM(f.Sales) AS Revenue,
        ROW_NUMBER() OVER (
            PARTITION BY l.Country
            ORDER BY SUM(f.Sales) DESC
        ) AS rn
    FROM fact_sales f
    JOIN dim_customer c
        ON f.customer_id = c.customer_id
    JOIN dim_location l
        ON f.location_id = l.location_id
    GROUP BY l.Country, c.customer_name
) ranked_customers
WHERE rn <= 3;


-- Q38. Revenue Share Percentage
SELECT
    c.customer_name,
    SUM(f.Sales) AS Revenue,
    ROUND(
        SUM(f.Sales) /
        SUM(SUM(f.Sales)) OVER () * 100,
        2
    ) AS Revenue_Share
FROM fact_sales f
JOIN dim_customer c
    ON f.customer_id = c.customer_id
GROUP BY c.customer_name;


-- Q39. Above Average Customers Using CTE
WITH customer_sales AS
(
    SELECT
        c.customer_name,
        SUM(f.Sales) AS Revenue
    FROM fact_sales f
    JOIN dim_customer c
        ON f.customer_id = c.customer_id
    GROUP BY c.customer_name
)
SELECT *
FROM customer_sales
WHERE Revenue >
(
    SELECT AVG(Revenue)
    FROM customer_sales
);


-- Q40. Top 5 Cities by Revenue
SELECT
    l.City,
    ROUND(SUM(f.Sales), 2) AS Revenue
FROM fact_sales f
JOIN dim_location l
    ON f.location_id = l.location_id
GROUP BY l.City
ORDER BY Revenue DESC
LIMIT 5;