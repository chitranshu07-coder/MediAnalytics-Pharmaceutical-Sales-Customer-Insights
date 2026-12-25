USE pharma_analytics;

SET SQL_SAFE_UPDATES = 0;

-- =====================================================
-- STEP 1 : CREATE BACKUP TABLES
-- =====================================================

DROP TABLE IF EXISTS sales_backup;
DROP TABLE IF EXISTS product_backup;

CREATE TABLE sales_backup AS
SELECT *
FROM sales;

CREATE TABLE product_backup AS
SELECT *
FROM product;

-- =====================================================
-- STEP 2 : REMOVE LEADING/TRAILING SPACES
-- =====================================================

UPDATE sales
SET
    Distributor = TRIM(Distributor),
    `Customer Name` = TRIM(`Customer Name`),
    City = TRIM(City),
    Country = TRIM(Country),
    Channel = TRIM(Channel),
    `Sub-channel` = TRIM(`Sub-channel`),
    `Product Name` = TRIM(`Product Name`),
    `Product Class` = TRIM(`Product Class`),
    `Name of Sales Rep` = TRIM(`Name of Sales Rep`),
    Manager = TRIM(Manager),
    `Sales Team` = TRIM(`Sales Team`);

UPDATE product
SET
    brand_name = TRIM(brand_name),
    manufacturer = TRIM(manufacturer),
    dosage_form = TRIM(dosage_form),
    pack_unit = TRIM(pack_unit),
    primary_ingredient = TRIM(primary_ingredient),
    primary_strength = TRIM(primary_strength),
    therapeutic_class = TRIM(therapeutic_class),
    packaging_raw = TRIM(packaging_raw),
    manufacturer_raw = TRIM(manufacturer_raw);

-- =====================================================
-- STEP 3 : STANDARDIZE TEXT
-- =====================================================

UPDATE sales
SET Country = UPPER(Country);

UPDATE sales
SET Channel = UPPER(Channel);

UPDATE sales
SET `Sub-channel` = UPPER(`Sub-channel`);

UPDATE sales
SET `Product Class` = UPPER(`Product Class`);

UPDATE sales
SET `Sales Team` = UPPER(`Sales Team`);

UPDATE product
SET dosage_form = UPPER(dosage_form)
WHERE dosage_form IS NOT NULL;

UPDATE product
SET therapeutic_class = UPPER(therapeutic_class)
WHERE therapeutic_class IS NOT NULL;

-- =====================================================
-- STEP 4 : HANDLE MISSING VALUES
-- =====================================================

UPDATE product
SET dosage_form = 'UNKNOWN'
WHERE dosage_form IS NULL;

UPDATE product
SET pack_unit = 'UNKNOWN'
WHERE pack_unit IS NULL;

UPDATE product
SET primary_ingredient = 'UNKNOWN'
WHERE primary_ingredient IS NULL;

UPDATE product
SET primary_strength = 'UNKNOWN'
WHERE primary_strength IS NULL;

UPDATE product
SET therapeutic_class = 'UNKNOWN'
WHERE therapeutic_class IS NULL;

-- =====================================================
-- STEP 5 : CHECK POTENTIAL DUPLICATES
-- =====================================================

SELECT
    Distributor,
    `Customer Name`,
    City,
    Country,
    `Product Name`,
    Sales,
    COUNT(*) AS Duplicate_Count
FROM sales
GROUP BY
    Distributor,
    `Customer Name`,
    City,
    Country,
    `Product Name`,
    Sales
HAVING COUNT(*) > 1
ORDER BY Duplicate_Count DESC;

-- =====================================================
-- STEP 6 : DATA VALIDATION
-- =====================================================

SELECT COUNT(*) AS Blank_Customers
FROM sales
WHERE TRIM(`Customer Name`) = '';

SELECT COUNT(*) AS Blank_Brands
FROM product
WHERE TRIM(brand_name) = '';

SELECT COUNT(*) AS Negative_Product_Prices
FROM product
WHERE price_inr < 0;

SELECT COUNT(*) AS Zero_Sales
FROM sales
WHERE Sales = 0;

SELECT COUNT(*) AS Zero_Quantity
FROM sales
WHERE Quantity = 0;

SELECT COUNT(*) AS Unknown_Dosage
FROM product
WHERE dosage_form = 'UNKNOWN';

SELECT COUNT(*) AS Unknown_Therapy
FROM product
WHERE therapeutic_class = 'UNKNOWN';

-- =====================================================
-- STEP 7 : FINAL QUALITY CHECK
-- =====================================================

SELECT COUNT(*) AS Sales_Rows
FROM sales;

SELECT COUNT(*) AS Product_Rows
FROM product;

SELECT COUNT(*) AS Unknown_Dosage
FROM product
WHERE dosage_form = 'UNKNOWN';

SELECT COUNT(*) AS Unknown_Therapy
FROM product
WHERE therapeutic_class = 'UNKNOWN';

SET SQL_SAFE_UPDATES = 1;sales_backup