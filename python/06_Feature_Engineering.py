# ==========================================================
# Pharma Sales Analytics
# Feature Engineering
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
# Load Data
# ----------------------------------------------------------

fact_sales = pd.read_sql("SELECT * FROM fact_sales", engine)

print("Data Loaded Successfully!")

# ==========================================================
# Average Selling Price
# ==========================================================

fact_sales["Average_Selling_Price"] = (
    fact_sales["Sales"] / fact_sales["Quantity"]
)

# ==========================================================
# Revenue Category
# ==========================================================

fact_sales["Revenue_Category"] = pd.cut(
    fact_sales["Sales"],
    bins=[-float("inf"), 1000, 5000, float("inf")],
    labels=["Low Revenue", "Medium Revenue", "High Revenue"]
)

# ==========================================================
# Order Size
# ==========================================================

fact_sales["Order_Size"] = pd.cut(
    fact_sales["Quantity"],
    bins=[0, 10, 25, float("inf")],
    labels=["Small", "Medium", "Large"]
)

# ==========================================================
# Price Category
# ==========================================================

fact_sales["Price_Category"] = pd.cut(
    fact_sales["Price"],
    bins=[0, 50, 100, float("inf")],
    labels=["Low Price", "Medium Price", "High Price"]
)

# ==========================================================
# Revenue per Unit
# ==========================================================

fact_sales["Revenue_Per_Unit"] = (
    fact_sales["Sales"] / fact_sales["Quantity"]
)

# ==========================================================
# Preview
# ==========================================================

print(fact_sales.head())

print("\nNew Columns Added:")

print(fact_sales.columns.tolist())