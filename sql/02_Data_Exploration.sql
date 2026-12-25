DESCRIBE sales;
DESCRIBE product;

SELECT COUNT(*) AS Total_Sales_Records
FROM sales;

SELECT COUNT(*) AS Total_Product_Records
FROM product;

SELECT *
FROM sales
LIMIT 10;

/* =====================================================
   DATA PROFILING - SALES TABLE
===================================================== */

-- Missing Values
SELECT
SUM(CASE WHEN Distributor IS NULL THEN 1 ELSE 0 END) AS Distributor_Nulls,
SUM(CASE WHEN `Customer Name` IS NULL THEN 1 ELSE 0 END) AS Customer_Nulls,
SUM(CASE WHEN City IS NULL THEN 1 ELSE 0 END) AS City_Nulls,
SUM(CASE WHEN Country IS NULL THEN 1 ELSE 0 END) AS Country_Nulls,
SUM(CASE WHEN Latitude IS NULL THEN 1 ELSE 0 END) AS Latitude_Nulls,
SUM(CASE WHEN Longitude IS NULL THEN 1 ELSE 0 END) AS Longitude_Nulls,
SUM(CASE WHEN Channel IS NULL THEN 1 ELSE 0 END) AS Channel_Nulls,
SUM(CASE WHEN `Sub-channel` IS NULL THEN 1 ELSE 0 END) AS SubChannel_Nulls,
SUM(CASE WHEN `Product Name` IS NULL THEN 1 ELSE 0 END) AS ProductName_Nulls,
SUM(CASE WHEN `Product Class` IS NULL THEN 1 ELSE 0 END) AS ProductClass_Nulls,
SUM(CASE WHEN Quantity IS NULL THEN 1 ELSE 0 END) AS Quantity_Nulls,
SUM(CASE WHEN Price IS NULL THEN 1 ELSE 0 END) AS Price_Nulls,
SUM(CASE WHEN Sales IS NULL THEN 1 ELSE 0 END) AS Sales_Nulls,
SUM(CASE WHEN Month IS NULL THEN 1 ELSE 0 END) AS Month_Nulls,
SUM(CASE WHEN Year IS NULL THEN 1 ELSE 0 END) AS Year_Nulls,
SUM(CASE WHEN `Name of Sales Rep` IS NULL THEN 1 ELSE 0 END) AS Rep_Nulls,
SUM(CASE WHEN Manager IS NULL THEN 1 ELSE 0 END) AS Manager_Nulls,
SUM(CASE WHEN `Sales Team` IS NULL THEN 1 ELSE 0 END) AS Team_Nulls
FROM sales;

-- Duplicate Check
SELECT COUNT(*) AS Total_Sales_Rows
FROM sales;

SELECT COUNT(DISTINCT CONCAT_WS('|',
Distributor,
`Customer Name`,
City,
Country,
`Product Name`,
Sales))
AS Unique_Sales_Rows
FROM sales;

-- Distinct Countries
SELECT DISTINCT Country
FROM sales
ORDER BY Country;

-- Distinct Channels
SELECT DISTINCT Channel
FROM sales
ORDER BY Channel;

-- Distinct Sub-Channels
SELECT DISTINCT `Sub-channel`
FROM sales
ORDER BY `Sub-channel`;

-- Distinct Product Classes
SELECT DISTINCT `Product Class`
FROM sales
ORDER BY `Product Class`;

-- Distinct Sales Teams
SELECT DISTINCT `Sales Team`
FROM sales
ORDER BY `Sales Team`;

-- Distinct Managers
SELECT DISTINCT Manager
FROM sales
ORDER BY Manager;

-- Distinct Years
SELECT DISTINCT Year
FROM sales
ORDER BY Year;

-- Distinct Months
SELECT DISTINCT Month
FROM sales
ORDER BY Month;

-- Sales Statistics
SELECT
MIN(Sales) AS Min_Sales,
MAX(Sales) AS Max_Sales,
AVG(Sales) AS Avg_Sales
FROM sales;

-- Quantity Statistics
SELECT
MIN(Quantity) AS Min_Qty,
MAX(Quantity) AS Max_Qty,
AVG(Quantity) AS Avg_Qty
FROM sales;

-- Negative Values
SELECT *
FROM sales
WHERE Sales < 0
   OR Quantity < 0
   OR Price < 0;


/* =====================================================
   DATA PROFILING - PRODUCT TABLE
===================================================== */

-- Missing Values
SELECT
SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END) AS ProductID_Nulls,
SUM(CASE WHEN brand_name IS NULL THEN 1 ELSE 0 END) AS BrandName_Nulls,
SUM(CASE WHEN manufacturer IS NULL THEN 1 ELSE 0 END) AS Manufacturer_Nulls,
SUM(CASE WHEN price_inr IS NULL THEN 1 ELSE 0 END) AS Price_Nulls,
SUM(CASE WHEN dosage_form IS NULL THEN 1 ELSE 0 END) AS DosageForm_Nulls,
SUM(CASE WHEN pack_size IS NULL THEN 1 ELSE 0 END) AS PackSize_Nulls,
SUM(CASE WHEN pack_unit IS NULL THEN 1 ELSE 0 END) AS PackUnit_Nulls,
SUM(CASE WHEN primary_ingredient IS NULL THEN 1 ELSE 0 END) AS Ingredient_Nulls,
SUM(CASE WHEN primary_strength IS NULL THEN 1 ELSE 0 END) AS Strength_Nulls,
SUM(CASE WHEN therapeutic_class IS NULL THEN 1 ELSE 0 END) AS Therapy_Nulls
FROM product;

-- Duplicate Check
SELECT COUNT(*) AS Total_Product_Rows
FROM product;

SELECT COUNT(DISTINCT product_id) AS Unique_ProductID
FROM product;

-- Product Statistics
SELECT
MIN(price_inr) AS Min_Product_Price,
MAX(price_inr) AS Max_Product_Price,
AVG(price_inr) AS Avg_Product_Price
FROM product;

-- Distinct Dosage Forms
SELECT DISTINCT dosage_form
FROM product
ORDER BY dosage_form;

-- Distinct Therapeutic Classes
SELECT DISTINCT therapeutic_class
FROM product
ORDER BY therapeutic_class;

-- Negative Prices
SELECT *
FROM product
WHERE price_inr < 0;

SELECT *
FROM product
LIMIT 10;