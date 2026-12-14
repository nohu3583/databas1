"""Show and update a product's discount percentage."""

from contextlib import closing

from mysql.connector import Error

from database import get_connection


def main():
    try:
        product_id = int(input("Product ID: "))
        with closing(get_connection()) as connection:
            with closing(connection.cursor()) as cursor:
                cursor.execute(
                    "SELECT Title, DiscountPercent FROM PRODUCT WHERE Product_ID = %s",
                    (product_id,),
                )
                product = cursor.fetchone()
                if product is None:
                    print("Product not found.")
                    return

                title, discount = product
                print(f"{title}: current discount is {discount}%.")
                new_discount = int(input("New discount (0-99): "))
                if not 0 <= new_discount <= 99:
                    print("Discount must be between 0 and 99.")
                    return

                cursor.execute(
                    "UPDATE PRODUCT SET DiscountPercent = %s WHERE Product_ID = %s",
                    (new_discount, product_id),
                )
                connection.commit()
                print(f"Discount saved: {new_discount}%.")
    except ValueError:
        print("Product ID and discount must be integers.")
    except Error as error:
        print(f"Database error: {error}")


if __name__ == "__main__":
    main()
