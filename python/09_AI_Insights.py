# ==========================================================
# Pharma Sales Analytics
# AI Insights Generation
# Part 1
# ==========================================================

import os
import warnings
import pandas as pd
import numpy as np
from sqlalchemy import create_engine

warnings.filterwarnings("ignore")

# ==========================================================
# DATABASE CONNECTION
# ==========================================================

engine = create_engine(
    "mysql+pymysql://root:5104@localhost/pharma_analytics"
)

# ==========================================================
# OUTPUT FOLDER
# ==========================================================

output_folder = "Outputs"

os.makedirs(output_folder, exist_ok=True)

print("="*60)
print("AI INSIGHTS GENERATION STARTED")
print("="*60)

# ==========================================================
# LOAD TABLES
# ==========================================================

fact_sales = pd.read_sql(
    "SELECT * FROM fact_sales",
    engine
)

dim_customer = pd.read_sql(
    "SELECT * FROM dim_customer",
    engine
)

dim_location = pd.read_sql(
    "SELECT * FROM dim_location",
    engine
)

dim_product = pd.read_sql(
    "SELECT * FROM dim_product_class",
    engine
)

dim_sales_rep = pd.read_sql(
    "SELECT * FROM dim_sales_rep",
    engine
)

dim_date = pd.read_sql(
    "SELECT * FROM dim_date",
    engine
)

print("Tables Loaded Successfully")

# ==========================================================
# DATA QUALITY CHECK
# ==========================================================

print("\nChecking Missing Values...\n")

tables = {
    "Fact Sales": fact_sales,
    "Customer": dim_customer,
    "Location": dim_location,
    "Product": dim_product,
    "Sales Rep": dim_sales_rep,
    "Date": dim_date
}

for table_name, table in tables.items():

    print("-"*50)

    print(table_name)

    print(table.isnull().sum())

print("\nChecking Duplicate Rows...\n")

for table_name, table in tables.items():

    duplicates = table.duplicated().sum()

    print(f"{table_name} : {duplicates}")

print("\nData Quality Check Completed")

# ==========================================================
# MERGE STAR SCHEMA
# ==========================================================

sales = (
    fact_sales
    .merge(
        dim_customer,
        on="customer_id",
        how="left"
    )
    .merge(
        dim_product,
        on="product_id",
        how="left"
    )
    .merge(
        dim_location,
        on="location_id",
        how="left"
    )
    .merge(
        dim_sales_rep,
        on="sales_rep_id",
        how="left"
    )
    .merge(
        dim_date,
        on="date_id",
        how="left"
    )
)

print("\nMerged Dataset Shape")

print(sales.shape)

# ==========================================================
# EXECUTIVE KPI SUMMARY
# ==========================================================

print("\nGenerating Executive KPIs...\n")

total_revenue = sales["Sales"].sum()

total_orders = sales["sales_id"].nunique()

total_customers = sales["customer_id"].nunique()

total_products = sales["product_id"].nunique()

total_quantity = sales["Quantity"].sum()

average_order_value = sales["Sales"].mean()

average_price = sales["Price"].mean()

executive_kpi = pd.DataFrame({

    "Metric":[

        "Total Revenue",

        "Total Orders",

        "Total Customers",

        "Total Products",

        "Total Quantity",

        "Average Order Value",

        "Average Price"

    ],

    "Value":[

        total_revenue,

        total_orders,

        total_customers,

        total_products,

        total_quantity,

        average_order_value,

        average_price

    ]

})

executive_kpi.to_csv(

    os.path.join(

        output_folder,

        "AI_Executive_KPI.csv"

    ),

    index=False

)

print(executive_kpi)

# ==========================================================
# PRODUCT ANALYSIS
# ==========================================================

print("\nGenerating Product Insights...\n")

product_sales = (

    sales

    .groupby(

        "Product Name",

        as_index=False

    )

    .agg(

        Revenue=("Sales","sum"),

        Quantity=("Quantity","sum"),

        Orders=("sales_id","count"),

        Average_Price=("Price","mean")

    )

)

product_sales = product_sales.sort_values(

    "Revenue",

    ascending=False

)

top_products = product_sales.head(10)

bottom_products = product_sales.tail(10)

top_products.to_csv(

    os.path.join(

        output_folder,

        "Top_Products_AI.csv"

    ),

    index=False

)

bottom_products.to_csv(

    os.path.join(

        output_folder,

        "Bottom_Products_AI.csv"

    ),

    index=False

)

print(top_products)

print("\nTop Product Analysis Completed")
# ==========================================================
# COUNTRY PERFORMANCE ANALYSIS
# ==========================================================

print("\nGenerating Country Analysis...\n")

country_sales = (

    sales

    .groupby(

        "Country",

        as_index=False

    )

    .agg(

        Revenue=("Sales","sum"),

        Quantity=("Quantity","sum"),

        Orders=("sales_id","count")

    )

)

country_sales["Revenue_%"] = (

    country_sales["Revenue"]

    /

    country_sales["Revenue"].sum()

) * 100

country_sales = country_sales.sort_values(

    "Revenue",

    ascending=False

)

best_country = country_sales.iloc[0]

worst_country = country_sales.iloc[-1]

country_sales.to_csv(

    os.path.join(

        output_folder,

        "Country_AI.csv"

    ),

    index=False

)

print(country_sales)

print("\nBest Country")

print(best_country)

print("\nWorst Country")

print(worst_country)

# ==========================================================
# SALES TEAM ANALYSIS
# ==========================================================

print("\nGenerating Sales Team Analysis...\n")

sales_team = (

    sales

    .groupby(

        "sales_team",

        as_index=False

    )

    .agg(

        Revenue=("Sales","sum"),

        Orders=("sales_id","count"),

        Quantity=("Quantity","sum")

    )

)

sales_team["Average_Order_Value"] = (

    sales_team["Revenue"]

    /

    sales_team["Orders"]

)

sales_team = sales_team.sort_values(

    "Revenue",

    ascending=False

)

sales_team.to_csv(

    os.path.join(

        output_folder,

        "Sales_Team_AI.csv"

    ),

    index=False

)

print(sales_team)

# ==========================================================
# MANAGER PERFORMANCE
# ==========================================================

print("\nGenerating Manager Analysis...\n")

manager = (

    sales

    .groupby(

        "Manager",

        as_index=False

    )

    .agg(

        Revenue=("Sales","sum"),

        Orders=("sales_id","count"),

        Quantity=("Quantity","sum")

    )

)

manager["Average_Order_Value"] = (

    manager["Revenue"]

    /

    manager["Orders"]

)

manager = manager.sort_values(

    "Revenue",

    ascending=False

)

manager.to_csv(

    os.path.join(

        output_folder,

        "Manager_AI.csv"

    ),

    index=False

)

print(manager)

# ==========================================================
# MONTHLY SALES TREND
# ==========================================================

print("\nGenerating Monthly Trend...\n")

monthly = (

    sales

    .groupby(

        ["Year","Month"],

        as_index=False

    )

    .agg(

        Revenue=("Sales","sum"),

        Orders=("sales_id","count"),

        Quantity=("Quantity","sum")

    )

)

monthly["Revenue_Growth_%"] = (

    monthly["Revenue"]

    .pct_change()

    *100

).round(2)

monthly.to_csv(

    os.path.join(

        output_folder,

        "Monthly_AI.csv"

    ),

    index=False

)

print(monthly)

# ==========================================================
# QUARTERLY TREND
# ==========================================================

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

sales["Quarter"] = sales["Month"].map(

    month_to_quarter

)

quarterly = (

    sales

    .groupby(

        ["Year","Quarter"],

        as_index=False

    )

    .agg(

        Revenue=("Sales","sum"),

        Orders=("sales_id","count")

    )

)

quarterly["Growth_%"] = (

    quarterly["Revenue"]

    .pct_change()

    *100

).round(2)

quarterly.to_csv(

    os.path.join(

        output_folder,

        "Quarterly_AI.csv"

    ),

    index=False

)

print(quarterly)

# ==========================================================
# AI INSIGHT TABLE
# ==========================================================

ai_insights = pd.DataFrame({

    "Category":[

        "Top Product",

        "Weak Product",

        "Best Country",

        "Weak Country",

        "Best Sales Team",

        "Best Manager"

    ],

    "Insight":[

        top_products.iloc[0]["Product Name"],

        bottom_products.iloc[0]["Product Name"],

        best_country["Country"],

        worst_country["Country"],

        sales_team.iloc[0]["sales_team"],

        manager.iloc[0]["Manager"]

    ]

})

ai_insights.to_csv(

    os.path.join(

        output_folder,

        "AI_Insights.csv"

    ),

    index=False

)

print("\nAI Insights Generated Successfully")

print(ai_insights)
# ==========================================================
# RISK ALERT ENGINE
# ==========================================================

print("\nGenerating Risk Alerts...\n")

risk_alerts = []

# ----------------------------------------------------------
# Low Revenue Products
# ----------------------------------------------------------

revenue_threshold = product_sales["Revenue"].mean() * 0.40

low_products = product_sales[
    product_sales["Revenue"] < revenue_threshold
]

for _, row in low_products.iterrows():

    risk_alerts.append({

        "Risk_Type": "Low Revenue Product",

        "Entity": row["Product Name"],

        "Message":
        f"{row['Product Name']} generated very low revenue."

    })

# ----------------------------------------------------------
# Low Country Revenue
# ----------------------------------------------------------

country_threshold = country_sales["Revenue"].mean() * 0.50

low_country = country_sales[
    country_sales["Revenue"] < country_threshold
]

for _, row in low_country.iterrows():

    risk_alerts.append({

        "Risk_Type":"Low Country Performance",

        "Entity":row["Country"],

        "Message":
        f"{row['Country']} requires marketing attention."

    })

# ----------------------------------------------------------
# Low Sales Team
# ----------------------------------------------------------

team_threshold = sales_team["Revenue"].mean() * 0.50

weak_team = sales_team[
    sales_team["Revenue"] < team_threshold
]

for _, row in weak_team.iterrows():

    risk_alerts.append({

        "Risk_Type":"Weak Sales Team",

        "Entity":row["sales_team"],

        "Message":
        f"{row['sales_team']} is below average."

    })

risk_alerts = pd.DataFrame(risk_alerts)

risk_alerts.to_csv(

    os.path.join(
        output_folder,
        "Risk_Alerts.csv"
    ),

    index=False

)

print(risk_alerts)

# ==========================================================
# BUSINESS RECOMMENDATION ENGINE
# ==========================================================

print("\nGenerating Business Recommendations...\n")

recommendations = []

recommendations.append({

    "Category":"Inventory",

    "Recommendation":
    f"Increase inventory of {top_products.iloc[0]['Product Name']}."

})

recommendations.append({

    "Category":"Promotion",

    "Recommendation":
    f"Launch promotional campaign for {bottom_products.iloc[0]['Product Name']}."

})

recommendations.append({

    "Category":"Country",

    "Recommendation":
    f"Replicate sales strategy of {best_country['Country']}."

})

recommendations.append({

    "Category":"Sales Team",

    "Recommendation":
    f"Reward sales team {sales_team.iloc[0]['sales_team']}."

})

recommendations.append({

    "Category":"Manager",

    "Recommendation":
    f"Recognize manager {manager.iloc[0]['Manager']}."

})

recommendations.append({

    "Category":"Business",

    "Recommendation":
    "Focus on low-performing products before expanding product portfolio."

})

recommendations = pd.DataFrame(recommendations)

recommendations.to_csv(

    os.path.join(
        output_folder,
        "Business_Recommendations.csv"
    ),

    index=False

)

print(recommendations)

# ==========================================================
# EXECUTIVE SUMMARY
# ==========================================================

print("\nGenerating Executive Summary...\n")

summary = f"""
====================================================

PHARMA SALES EXECUTIVE SUMMARY

====================================================

Total Revenue        : {total_revenue:,.2f}

Total Orders         : {total_orders}

Total Customers      : {total_customers}

Top Product          : {top_products.iloc[0]['Product Name']}

Weak Product         : {bottom_products.iloc[0]['Product Name']}

Best Country         : {best_country['Country']}

Weak Country         : {worst_country['Country']}

Best Sales Team      : {sales_team.iloc[0]['sales_team']}

Best Manager         : {manager.iloc[0]['Manager']}

Business Recommendation

Increase inventory of top-selling products.

Run promotions for weak-performing products.

Expand strategy of top-performing country.

Reward high-performing sales teams.

Improve performance in weak countries.

====================================================
"""

with open(

    os.path.join(
        output_folder,
        "Executive_Summary.txt"
    ),

    "w",
    encoding="utf-8"

) as file:

    file.write(summary)

print(summary)

# ==========================================================
# EXPORT ADDITIONAL AI DATASETS
# ==========================================================

product_sales.to_csv(
    os.path.join(output_folder, "Product_Performance_AI.csv"),
    index=False
)

country_sales.to_csv(
    os.path.join(output_folder, "Country_Performance_AI.csv"),
    index=False
)

sales_team.to_csv(
    os.path.join(output_folder, "Sales_Team_Performance_AI.csv"),
    index=False
)

manager.to_csv(
    os.path.join(output_folder, "Manager_Performance_AI.csv"),
    index=False
)

monthly.to_csv(
    os.path.join(output_folder, "Monthly_Trend_AI.csv"),
    index=False
)

quarterly.to_csv(
    os.path.join(output_folder, "Quarterly_Trend_AI.csv"),
    index=False
)

print("\n=========================================")
print("AI INSIGHTS GENERATED SUCCESSFULLY")
print("All AI files exported to Outputs folder.")
print("=========================================")