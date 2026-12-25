import pandas as pd
from sqlalchemy import create_engine

# -----------------------------
# Create Database Engine
# -----------------------------

engine = create_engine(
    "mysql+pymysql://root:5104@localhost/pharma_analytics"
)

print("Database Connected Successfully!\n")

# -----------------------------
# Load Tables
# -----------------------------

fact_sales = pd.read_sql("SELECT * FROM fact_sales", engine)

dim_customer = pd.read_sql("SELECT * FROM dim_customer", engine)

dim_location = pd.read_sql("SELECT * FROM dim_location", engine)

dim_product_class = pd.read_sql(
    "SELECT * FROM dim_product_class",
    engine
)

dim_sales_rep = pd.read_sql(
    "SELECT * FROM dim_sales_rep",
    engine
)

dim_manager = pd.read_sql(
    "SELECT * FROM dim_manager",
    engine
)

dim_date = pd.read_sql(
    "SELECT * FROM dim_date",
    engine
)

# -----------------------------
# Display Shapes
# -----------------------------

print("========== TABLE SHAPES ==========\n")

print("Fact Sales      :", fact_sales.shape)
print("Customer        :", dim_customer.shape)
print("Location        :", dim_location.shape)
print("Product Class   :", dim_product_class.shape)
print("Sales Rep       :", dim_sales_rep.shape)
print("Manager         :", dim_manager.shape)
print("Date            :", dim_date.shape)

print("\nData Loaded Successfully.")