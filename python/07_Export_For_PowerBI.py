# ==========================================================
# Pharma Sales Analytics
# Export Data for Power BI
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

dim_customer = pd.read_sql("SELECT * FROM dim_customer", engine)

dim_location = pd.read_sql("SELECT * FROM dim_location", engine)

dim_product = pd.read_sql("SELECT * FROM dim_product_class", engine)

dim_sales_rep = pd.read_sql("SELECT * FROM dim_sales_rep", engine)

dim_date = pd.read_sql("SELECT * FROM dim_date", engine)

# ----------------------------------------------------------
# Export Dimension Tables
# ----------------------------------------------------------

fact_sales.to_csv(
    os.path.join(output_folder, "fact_sales.csv"),
    index=False
)

dim_customer.to_csv(
    os.path.join(output_folder, "dim_customer.csv"),
    index=False
)

dim_location.to_csv(
    os.path.join(output_folder, "dim_location.csv"),
    index=False
)

dim_product.to_csv(
    os.path.join(output_folder, "dim_product.csv"),
    index=False
)

dim_sales_rep.to_csv(
    os.path.join(output_folder, "dim_sales_rep.csv"),
    index=False
)

dim_date.to_csv(
    os.path.join(output_folder, "dim_date.csv"),
    index=False
)

print("Dimension tables exported successfully!")

# ----------------------------------------------------------
# Executive KPI Summary
# ----------------------------------------------------------

kpi = pd.DataFrame({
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
        fact_sales["Sales"].mean()
    ]
})

kpi.to_csv(
    os.path.join(output_folder, "Executive_KPI.csv"),
    index=False
)

print("Executive KPI exported successfully!")

print("\nAll files exported successfully!")