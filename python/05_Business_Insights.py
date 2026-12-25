# ==========================================================
# Pharma Sales Analytics
# Business Insights Generation
# ==========================================================

import pandas as pd
from sqlalchemy import create_engine

# ----------------------------------------------------------
# Database Connection
# ----------------------------------------------------------

engine = create_engine(
    "mysql+pymysql://root:5104@localhost/pharma_analytics"
)

# ----------------------------------------------------------
# Load Tables
# ----------------------------------------------------------

fact_sales = pd.read_sql("SELECT * FROM fact_sales", engine)

dim_customer = pd.read_sql("SELECT * FROM dim_customer", engine)

dim_location = pd.read_sql("SELECT * FROM dim_location", engine)

dim_product = pd.read_sql("SELECT * FROM dim_product_class", engine)

dim_sales_rep = pd.read_sql("SELECT * FROM dim_sales_rep", engine)

dim_date = pd.read_sql("SELECT * FROM dim_date", engine)

print("Tables Loaded Successfully!")

# ==========================================================
# EXECUTIVE KPI SUMMARY
# ==========================================================

print("\n========== EXECUTIVE KPIs ==========\n")

total_revenue = fact_sales["Sales"].sum()
total_transactions = fact_sales["sales_id"].nunique()
total_customers = fact_sales["customer_id"].nunique()
total_products = fact_sales["product_id"].nunique()
average_order_value = fact_sales["Sales"].mean()

print(f"Total Revenue       : {total_revenue:,.2f}")
print(f"Total Transactions  : {total_transactions}")
print(f"Total Customers     : {total_customers}")
print(f"Total Products      : {total_products}")
print(f"Average Order Value : {average_order_value:,.2f}")

# ==========================================================
# TOP 10 CUSTOMERS
# ==========================================================

print("\n========== TOP 10 CUSTOMERS ==========\n")

top_customers = (
    fact_sales
    .groupby("customer_id", as_index=False)
    .agg(Total_Revenue=("Sales", "sum"))
    .sort_values("Total_Revenue", ascending=False)
    .head(10)
)

print(top_customers)

# ==========================================================
# TOP 10 PRODUCTS
# ==========================================================

print("\n========== TOP 10 PRODUCTS ==========\n")

top_products = (
    fact_sales
    .groupby("product_id", as_index=False)
    .agg(Total_Revenue=("Sales", "sum"))
    .sort_values("Total_Revenue", ascending=False)
    .head(10)
)

print(top_products)

# ==========================================================
# COUNTRY PERFORMANCE
# ==========================================================

print("\n========== COUNTRY PERFORMANCE ==========\n")

country_sales = (
    fact_sales
    .merge(dim_location, on="location_id")
    .groupby("Country", as_index=False)
    .agg(Total_Revenue=("Sales", "sum"))
    .sort_values("Total_Revenue", ascending=False)
)

print(country_sales)

# ==========================================================
# SALES TEAM PERFORMANCE
# ==========================================================

print("\n========== SALES TEAM PERFORMANCE ==========\n")

team_sales = (
    fact_sales
    .merge(dim_sales_rep, on="sales_rep_id")
    .groupby("sales_team", as_index=False)
    .agg(Total_Revenue=("Sales", "sum"))
    .sort_values("Total_Revenue", ascending=False)
)

print(team_sales)

# ==========================================================
# MANAGER PERFORMANCE
# ==========================================================

print("\n========== MANAGER PERFORMANCE ==========\n")

manager_sales = (
    fact_sales
    .merge(dim_sales_rep, on="sales_rep_id")
    .groupby("Manager", as_index=False)
    .agg(Total_Revenue=("Sales", "sum"))
    .sort_values("Total_Revenue", ascending=False)
)

print(manager_sales)

# ==========================================================
# MONTHLY SALES TREND
# ==========================================================

print("\n========== MONTHLY SALES ==========\n")

monthly_sales = (
    fact_sales
    .merge(dim_date, on="date_id")
    .groupby(["Year", "Month"], as_index=False)
    .agg(Total_Revenue=("Sales", "sum"))
)

print(monthly_sales)

# ==========================================================
# QUARTERLY SALES TREND
# ==========================================================

print("\n========== QUARTERLY SALES ==========\n")

quarterly_data = fact_sales.merge(dim_date, on="date_id")

month_to_quarter = {
    "January": "Q1",
    "February": "Q1",
    "March": "Q1",
    "April": "Q2",
    "May": "Q2",
    "June": "Q2",
    "July": "Q3",
    "August": "Q3",
    "September": "Q3",
    "October": "Q4",
    "November": "Q4",
    "December": "Q4"
}

quarterly_data["Quarter"] = quarterly_data["Month"].map(month_to_quarter)

quarterly_sales = (
    quarterly_data
    .groupby(["Year", "Quarter"], as_index=False)
    .agg(Total_Revenue=("Sales", "sum"))
    .sort_values(["Year", "Quarter"])
)

print(quarterly_sales)
# ==========================================================
# YEARLY SALES TREND
# ==========================================================

print("\n========== YEARLY SALES ==========\n")

yearly_sales = (
    fact_sales
    .merge(dim_date, on="date_id")
    .groupby("Year", as_index=False)
    .agg(Total_Revenue=("Sales", "sum"))
)

print(yearly_sales)

print("\nBusiness Insights Generated Successfully!")