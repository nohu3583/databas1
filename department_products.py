"""List a department's children, or its products if it is a leaf."""

from contextlib import closing

from mysql.connector import Error

from database import get_connection


def main():
    try:
        department_id = int(input("Department ID: "))
        with closing(get_connection()) as connection:
            with closing(connection.cursor()) as cursor:
                cursor.execute(
                    "SELECT Name FROM DEPARTMENT WHERE DepartmentID = %s",
                    (department_id,),
                )
                department = cursor.fetchone()
                if department is None:
                    print("Department not found.")
                    return

                cursor.execute(
                    "SELECT DepartmentID, Name FROM DEPARTMENT "
                    "WHERE ParentDepartmentID = %s ORDER BY DepartmentID",
                    (department_id,),
                )
                children = cursor.fetchall()

                if children:
                    print(f"Child departments of {department[0]}:")
                    for child_id, name in children:
                        print(f"{child_id}\t{name}")
                else:
                    cursor.execute(
                        "SELECT Product_ID, Title, CurrentRetailPrice FROM PRODUCT "
                        "WHERE DepartmentID = %s ORDER BY Product_ID",
                        (department_id,),
                    )
                    products = cursor.fetchall()
                    print(f"Products in {department[0]} (prices after discount):")
                    for product_id, title, price in products:
                        print(f"{product_id}\t{title}\t{price:.2f}")
                    if not products:
                        print("No products in this department.")
    except ValueError:
        print("Department ID must be an integer.")
    except Error as error:
        print(f"Database error: {error}")


if __name__ == "__main__":
    main()
