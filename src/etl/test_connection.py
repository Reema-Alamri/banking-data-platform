import psycopg

connection = psycopg.connect(
    "dbname=banking_platform user=reemaomar"
)

print("✅ Connected to PostgreSQL successfully!")

connection.close()
