SELECT
SUM(customer_id IS NULL) AS Missing_Customers,
SUM(location_id IS NULL) AS Missing_Locations,
SUM(product_id IS NULL) AS Missing_Products,
SUM(sales_rep_id IS NULL) AS Missing_Sales_Reps,
SUM(date_id IS NULL) AS Missing_Dates
FROM fact_sales;