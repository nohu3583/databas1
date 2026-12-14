"""Export Part E from MySQL without changing the database or its data."""

from pathlib import Path

from database import get_connection


def quote_identifier(value):
    return "`" + value.replace("`", "``") + "`"


def main():
    output = Path(__file__).with_name("part_e_schema.sql")
    connection = get_connection()
    try:
        cursor = connection.cursor()
        try:
            cursor.execute("SELECT VERSION(), DATABASE()")
            version, database = cursor.fetchone()
            cursor.execute("SHOW FULL TABLES WHERE Table_type = 'BASE TABLE'")
            tables = sorted(row[0] for row in cursor.fetchall())
            if not tables:
                raise RuntimeError("The selected database has no tables to export.")

            statements = [
                "-- Part E: schema obtained from the database system",
                f"-- MySQL version: {version}",
                "-- Source: SELECT VERSION(), DATABASE(); SHOW FULL TABLES;",
                "--         SHOW CREATE TABLE for each base table.",
                "-- Schema only: no user or order data is exported.",
                "-- Reference export; keep schema.sql as the handwritten creation script.",
                f"USE {quote_identifier(database)};",
            ]
            for table in tables:
                cursor.execute(f"SHOW CREATE TABLE {quote_identifier(table)}")
                _, definition = cursor.fetchone()
                statements.extend(["", definition + ";"])
        finally:
            cursor.close()
    finally:
        connection.close()

    output.write_text("\n".join(statements) + "\n", encoding="utf-8")
    print(f"Exported {len(tables)} tables from {database} to {output}")


if __name__ == "__main__":
    main()
