import pandas as pd
from sqlalchemy import create_engine

# -----------------------------
# Database Connection
# -----------------------------

engine = create_engine(
    "mysql+pymysql://root:5104@localhost/pharma_analytics"
)

# -----------------------------
# Load Tables
# -----------------------------

fact_sales = pd.read_sql("SELECT * FROM fact_sales", engine)
dim_customer = pd.read_sql("SELECT * FROM dim_customer", engine)
dim_location = pd.read_sql("SELECT * FROM dim_location", engine)
dim_product_class = pd.read_sql("SELECT * FROM dim_product_class", engine)

print("=" * 60)
print("DATA VALIDATION REPORT")
print("=" * 60)

# -----------------------------
# Missing Values
# -----------------------------

print("\nMissing Values in fact_sales")
print(fact_sales.isnull().sum())

print("\nMissing Values in dim_customer")
print(dim_customer.isnull().sum())

print("\nMissing Values in dim_location")
print(dim_location.isnull().sum())

print("\nMissing Values in dim_product_class")
print(dim_product_class.isnull().sum())

# -----------------------------
# Duplicate Rows
# -----------------------------

print("\nDuplicate Rows")

print("fact_sales :", fact_sales.duplicated().sum())
print("dim_customer :", dim_customer.duplicated().sum())
print("dim_location :", dim_location.duplicated().sum())
print("dim_product_class :", dim_product_class.duplicated().sum())

# -----------------------------
# Data Types
# -----------------------------

print("\nData Types (fact_sales)")
print(fact_sales.dtypes)

# -----------------------------
# Dataset Shapes
# -----------------------------

print("\nDataset Shapes")

print("fact_sales :", fact_sales.shape)
print("dim_customer :", dim_customer.shape)
print("dim_location :", dim_location.shape)
print("dim_product_class :", dim_product_class.shape)

print("\nData Validation Completed Successfully.")