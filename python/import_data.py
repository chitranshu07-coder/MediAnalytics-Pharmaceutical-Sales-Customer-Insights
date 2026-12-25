import pandas as pd
from sqlalchemy import create_engine

# -----------------------------
# MySQL Connection Details
# -----------------------------
username = "root"
password = "5104"
host = "localhost"
port = "3306"
database = "pharma_analytics"

# Create connection
engine = create_engine(
    f"mysql+pymysql://{username}:{password}@{host}:{port}/{database}"
)

# -----------------------------
# Read Files
# -----------------------------
sales = pd.read_csv("sales.csv", encoding="utf-8")
product = pd.read_csv("product.csv", encoding="utf-8")

# -----------------------------
# Upload to MySQL
# -----------------------------
sales.to_sql(
    "sales",
    con=engine,
    if_exists="replace",
    index=False
)

product.to_sql(
    "product",
    con=engine,
    if_exists="replace",
    index=False
)

print("Data imported successfully!")