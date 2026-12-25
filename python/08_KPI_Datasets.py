# ==========================================================
# Pharma Sales Analytics
# KPI Dataset Generation for Power BI
# ==========================================================

import os
import pandas as pd
from sqlalchemy import create_engine

# ----------------------------------------------------------
# Database Connection
# ----------------------------------------------------------

engine = create_engine(
    "mysql+pymysql://root:5104@localhost/pharma_analytics"
)

# ----------------------------------------------------------
# Output Folder
# ----------------------------------------------------------

output_folder = "Outputs"

os.makedirs(output_folder, exist_ok=True)

# ----------------------------------------------------------
# Load Tables
# ----------------------------------------------------------

fact_sales = pd.read_sql("SELECT * FROM fact_sales", engine)

dim_location = pd.read_sql("SELECT * FROM dim_location", engine)

dim_sales_rep = pd.read_sql("SELECT * FROM dim_sales_rep", engine)

dim_date = pd.read_sql("SELECT * FROM dim_date", engine)

print("Tables Loaded Successfully!")

executive_kpi = pd.DataFrame({
    "Metric": [
        "Total Revenue",
        "Total Transactions",
        "Total Customers",
        "Total Products",
        "Average Order Value"
    ],
    "Value": [
        fact_sales["Sales"].sum(),
        fact_sales["sales_id"].nunique(),
        fact_sales["customer_id"].nunique(),
        fact_sales["product_id"].nunique(),
        round(fact_sales["Sales"].mean(),2)
    ]
})

executive_kpi.to_csv(
    f"{output_folder}/Executive_KPI.csv",
    index=False
)

top_customers = (
    fact_sales
    .groupby("customer_id", as_index=False)
    .agg(
        Total_Revenue=("Sales","sum"),
        Total_Quantity=("Quantity","sum")
    )
    .sort_values("Total_Revenue",ascending=False)
)

top_customers.to_csv(
    f"{output_folder}/Top_Customers.csv",
    index=False
)

top_products = (
    fact_sales
    .groupby("product_id",as_index=False)
    .agg(
        Total_Revenue=("Sales","sum"),
        Total_Quantity=("Quantity","sum")
    )
    .sort_values("Total_Revenue",ascending=False)
)

top_products.to_csv(
    f"{output_folder}/Top_Products.csv",
    index=False
)

country_sales = (
    fact_sales
    .merge(dim_location,on="location_id")
    .groupby("Country",as_index=False)
    .agg(
        Total_Revenue=("Sales","sum"),
        Total_Quantity=("Quantity","sum")
    )
    .sort_values("Total_Revenue",ascending=False)
)

country_sales.to_csv(
    f"{output_folder}/Country_Performance.csv",
    index=False
)

team_sales = (
    fact_sales
    .merge(dim_sales_rep,on="sales_rep_id")
    .groupby("sales_team",as_index=False)
    .agg(
        Total_Revenue=("Sales","sum"),
        Total_Quantity=("Quantity","sum")
    )
    .sort_values("Total_Revenue",ascending=False)
)

team_sales.to_csv(
    f"{output_folder}/Sales_Team_Performance.csv",
    index=False
)

manager_sales = (
    fact_sales
    .merge(dim_sales_rep,on="sales_rep_id")
    .groupby("Manager",as_index=False)
    .agg(
        Total_Revenue=("Sales","sum"),
        Total_Quantity=("Quantity","sum")
    )
    .sort_values("Total_Revenue",ascending=False)
)

manager_sales.to_csv(
    f"{output_folder}/Manager_Performance.csv",
    index=False
)

monthly_sales = (
    fact_sales
    .merge(dim_date,on="date_id")
    .groupby(["Year","Month"],as_index=False)
    .agg(
        Total_Revenue=("Sales","sum"),
        Total_Quantity=("Quantity","sum")
    )
)

monthly_sales.to_csv(
    f"{output_folder}/Monthly_Sales.csv",
    index=False
)

quarterly_data = fact_sales.merge(dim_date,on="date_id")

month_to_quarter = {
    "January":"Q1",
    "February":"Q1",
    "March":"Q1",
    "April":"Q2",
    "May":"Q2",
    "June":"Q2",
    "July":"Q3",
    "August":"Q3",
    "September":"Q3",
    "October":"Q4",
    "November":"Q4",
    "December":"Q4"
}

quarterly_data["Quarter"] = quarterly_data["Month"].map(month_to_quarter)

quarterly_sales = (
    quarterly_data
    .groupby(["Year","Quarter"],as_index=False)
    .agg(
        Total_Revenue=("Sales","sum"),
        Total_Quantity=("Quantity","sum")
    )
)

quarterly_sales.to_csv(
    f"{output_folder}/Quarterly_Sales.csv",
    index=False
)

yearly_sales = (
    fact_sales
    .merge(dim_date,on="date_id")
    .groupby("Year",as_index=False)
    .agg(
        Total_Revenue=("Sales","sum"),
        Total_Quantity=("Quantity","sum")
    )
)

yearly_sales.to_csv(
    f"{output_folder}/Yearly_Sales.csv",
    index=False
)

print("="*60)
print("ALL KPI DATASETS GENERATED SUCCESSFULLY")
print("="*60)

print("Files Created:")

print("- Executive_KPI.csv")
print("- Top_Customers.csv")
print("- Top_Products.csv")
print("- Country_Performance.csv")
print("- Sales_Team_Performance.csv")
print("- Manager_Performance.csv")
print("- Monthly_Sales.csv")
print("- Quarterly_Sales.csv")
print("- Yearly_Sales.csv")