
import pyodbc
from decimal import Decimal
from contextlib import closing


server = "YOUR_SQL_SERVER_NAME"
database = "HR_AgenticAI"

connection_string = (
    "DRIVER={ODBC Driver 18 for SQL Server};"
    f"SERVER={server};"
    f"DATABASE={database};"
    "Trusted_Connection=yes;"
    "Encrypt=yes;"
    "TrustServerCertificate=yes;"
)


def get_connection():
    return pyodbc.connect(connection_string)


def execute_query(query):

    with closing(get_connection()) as conn:

        with closing(conn.cursor()) as cursor:

            cursor.execute(query)

            if cursor.description is None:
                return []

            columns = [
                column[0]
                for column in cursor.description
            ]

            results = []

            for row in cursor.fetchall():

                record = {
                    column: float(value)
                    if isinstance(value, Decimal)
                    else value
                    for column, value in zip(columns, row)
                }

                results.append(record)

            return results


if __name__ == "__main__":

    query = "SELECT * FROM gold.vw_Workforce_KPIs"

    results = execute_query(query)

    print(results)
