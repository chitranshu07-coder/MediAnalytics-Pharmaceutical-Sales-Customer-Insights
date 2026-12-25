import pandas as pd
from sqlalchemy import create_engine

engine = create_engine(
    "mysql+pymysql://root:5104@localhost/pharma_analytics"
)

dim_date = pd.read_sql("SELECT * FROM dim_date", engine)

print(dim_date["Month"].unique())