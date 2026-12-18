import os
from pathlib import Path

import pyodbc
from dotenv import load_dotenv

load_dotenv(Path(__file__).with_name(".env"), interpolate=False)


def connection_value(name):
    return "{" + os.environ[name].replace("}", "}}") + "}"


def get_connection():
    connection_string = (
        f"DRIVER={connection_value('DB_DRIVER')};"
        f"SERVER={connection_value('DB_SERVER')};"
        f"DATABASE={connection_value('DB_NAME')};"
        f"UID={connection_value('DB_USER')};"
        f"PWD={connection_value('DB_PASSWORD')};"
        "Encrypt=yes;"
        "TrustServerCertificate=yes;"
    )

    return pyodbc.connect(connection_string, timeout=15)


if __name__ == "__main__":
    connection = get_connection()

    try:
        row = connection.cursor().execute("SELECT DB_NAME()").fetchone()
        print("Connected to database:", row[0])
    finally:
        connection.close()