USE pharma_analytics;

-- =====================================================
-- CREATE CUSTOMER DIMENSION
-- =====================================================

DROP TABLE IF EXISTS dim_customer;

CREATE TABLE dim_customer AS
SELECT DISTINCT
    `Customer Name` AS customer_name,
    Channel,
    `Sub-channel` AS sub_channel
FROM sales;

ALTER TABLE dim_customer
ADD customer_id INT AUTO_INCREMENT PRIMARY KEY FIRST;


-- =====================================================
-- CREATE LOCATION DIMENSION
-- =====================================================

DROP TABLE IF EXISTS dim_location;

CREATE TABLE dim_location AS
SELECT DISTINCT
    City,
    Country,
    Latitude,
    Longitude
FROM sales;

ALTER TABLE dim_location
ADD location_id INT AUTO_INCREMENT PRIMARY KEY FIRST;


-- =====================================================
-- CREATE MANAGER DIMENSION
-- =====================================================

DROP TABLE IF EXISTS dim_manager;

CREATE TABLE dim_manager AS
SELECT DISTINCT
    Manager
FROM sales;

ALTER TABLE dim_manager
ADD manager_id INT AUTO_INCREMENT PRIMARY KEY FIRST;


-- =====================================================
-- CREATE SALES REP DIMENSION
-- =====================================================

DROP TABLE IF EXISTS dim_sales_rep;

CREATE TABLE dim_sales_rep AS
SELECT DISTINCT
    `Name of Sales Rep` AS sales_rep_name,
    Manager,
    `Sales Team` AS sales_team
FROM sales;

ALTER TABLE dim_sales_rep
ADD sales_rep_id INT AUTO_INCREMENT PRIMARY KEY FIRST;


-- =====================================================
-- CREATE PRODUCT CLASS DIMENSION
-- =====================================================

DROP TABLE IF EXISTS dim_product_class;

CREATE TABLE dim_product_class AS
SELECT DISTINCT
    `Product Name`,
    `Product Class`
FROM sales;

ALTER TABLE dim_product_class
ADD product_id INT AUTO_INCREMENT PRIMARY KEY FIRST;


-- =====================================================
-- CREATE DATE DIMENSION
-- =====================================================

DROP TABLE IF EXISTS dim_date;

CREATE TABLE dim_date AS
SELECT DISTINCT
    Month,
    Year
FROM sales;

ALTER TABLE dim_date
ADD date_id INT AUTO_INCREMENT PRIMARY KEY FIRST;


-- =====================================================
-- CREATE FACT TABLE
-- =====================================================

DROP TABLE IF EXISTS fact_sales;

CREATE TABLE fact_sales AS
SELECT

    s.Distributor,

    c.customer_id,

    l.location_id,

    p.product_id,

    r.sales_rep_id,

    d.date_id,

    s.Quantity,

    s.Price,

    s.Sales

FROM sales s

LEFT JOIN dim_customer c
ON s.`Customer Name` = c.customer_name
AND s.Channel = c.Channel
AND s.`Sub-channel` = c.sub_channel

LEFT JOIN dim_location l
ON s.City = l.City
AND s.Country = l.Country

LEFT JOIN dim_product_class p
ON s.`Product Name` = p.`Product Name`
AND s.`Product Class` = p.`Product Class`

LEFT JOIN dim_sales_rep r
ON s.`Name of Sales Rep` = r.sales_rep_name
AND s.Manager = r.Manager
AND s.`Sales Team` = r.sales_team

LEFT JOIN dim_date d
ON s.Month = d.Month
AND s.Year = d.Year;

ALTER TABLE fact_sales
ADD sales_id INT AUTO_INCREMENT PRIMARY KEY FIRST;