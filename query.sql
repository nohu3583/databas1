-- Welcome text for the homepage
SELECT ShortDescription
FROM DEPARTMENT
WHERE DepartmentID = 1;

-- List of the top level departments with fields needed for the homepage
SELECT DepartmentID, Name, ShortDescription
FROM DEPARTMENT
WHERE ParentDepartmentID IS NULL
AND DepartmentID <> 1;

-- List of the featured products with fields needed for the homepage
SELECT
    Product_ID,
    Title,
    Short_Description,
    CurrentRetailPrice,
    DiscountPercent
FROM PRODUCT 
WHERE IsFeatured = TRUE;

-- Given a product, list all keyword-related products
-- Use ? when using parametered statements for python code
SELECT DISTINCT
    related.Product_ID,
    related.Title,
    related.Short_Description,
    related.CurrentRetailPrice
FROM TAGGEDWITH AS source_tag
JOIN TAGGEDWITH AS related_tag
    ON related_tag.KeywordID = source_tag.KeywordID
JOIN PRODUCT AS related
    ON related.Product_ID = related_tag.Product_ID
WHERE source_tag.Product_ID = 1
  AND related.Product_ID <> source_tag.Product_ID;

-- Given a department, list of all its products (title, short description, current retail price) with their
-- average rating
-- Use ? when using parametered statements for python code
SELECT
    p.Title,
    p.Short_Description,
    p.CurrentRetailPrice,
    (
        SELECT ROUND(AVG(r.Rating), 2)
        FROM REVIEW AS r
        WHERE r.Product_ID = p.Product_ID
    ) AS AvgRating
FROM PRODUCT AS p
WHERE p.DepartmentID = 4;

-- List of all products on sale sorted by the discount percentage (starting with the biggest discount)
SELECT
    Product_ID,
    Title,
    DiscountPercent,
    CurrentRetailPrice AS SalePrice
FROM PRODUCT
WHERE DiscountPercent > 0
ORDER BY DiscountPercent DESC;

-- List 10 best-selling products (in last 30 days)
WITH ProductSales AS (
    SELECT oi.Product_ID,
        SUM(oi.Quantity) AS UnitsSold
    FROM ORDERITEM oi
    JOIN ORDERS o
        ON o.OrderID = oi.OrderID
    WHERE o.OrderDate >= CURDATE() - INTERVAL 30 DAY
    GROUP BY oi.Product_ID
)
SELECT
    p.Product_ID,
    p.Title,
    p.Short_Description,
    ps.UnitsSold
FROM ProductSales ps
JOIN PRODUCT p
    ON ps.Product_ID = p.Product_ID
ORDER BY ps.UnitsSold DESC
LIMIT 10;

-- Write an SQL query as complex as possible (but still doing something useful).
-- Wont do right now
