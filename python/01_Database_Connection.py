import mysql.connector

conn = None

try:
    conn = mysql.connector.connect(
        host="localhost",
        user="root",
        password="5104",
        database="pharma_analytics"
    )

    print("Database Connected Successfully!")

except mysql.connector.Error as err:
    print(err)

finally:
    if conn is not None and conn.is_connected():
        conn.close()
        print("Connection Closed")