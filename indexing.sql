SELECT VERSION() AS mysql_version, DATABASE() AS database_before_use;

USE group_project;

SELECT DATABASE() AS active_database;

-- Load representative test data before running this script.
-- EXPLAIN returns execution plans, not the rows produced by the queries.
SELECT
    (SELECT COUNT(*) FROM DEPARTMENT) AS departments,
    (SELECT COUNT(*) FROM PRODUCT) AS products,
    (SELECT COUNT(*) FROM REVIEW) AS reviews,
    (SELECT COUNT(*) FROM ORDERS) AS orders,
    (SELECT COUNT(*) FROM ORDERITEM) AS order_items;

-- The conditional drops make it safe to rerun when these indexes already exist.
-- Preserve a single-column foreign-key index before dropping the composite index.
SET @create_review_fk_index = IF(
    EXISTS (
        SELECT 1
        FROM information_schema.statistics AS s
        WHERE s.table_schema = DATABASE()
          AND s.table_name = 'REVIEW'
          AND s.column_name = 'Product_ID'
          AND s.seq_in_index = 1
          AND NOT EXISTS (
              SELECT 1
              FROM information_schema.statistics AS s2
              WHERE s2.table_schema = s.table_schema
                AND s2.table_name = s.table_name
                AND s2.index_name = s.index_name
                AND s2.seq_in_index > 1
          )
    ),
    'DO 0',
    'CREATE INDEX idx_review_product_baseline ON REVIEW (Product_ID)'
);
PREPARE create_review_fk_index_stmt FROM @create_review_fk_index;
EXECUTE create_review_fk_index_stmt;
DEALLOCATE PREPARE create_review_fk_index_stmt;

SET @drop_review_index = IF(
    EXISTS (
        SELECT 1
        FROM information_schema.statistics
        WHERE table_schema = DATABASE()
          AND table_name = 'REVIEW'
          AND index_name = 'idx_review_product_rating'
    ),
    'ALTER TABLE REVIEW DROP INDEX idx_review_product_rating',
    'DO 0'
);

PREPARE drop_review_index_stmt FROM @drop_review_index;
EXECUTE drop_review_index_stmt;
DEALLOCATE PREPARE drop_review_index_stmt;

SET @drop_orders_index = IF(
    EXISTS (
        SELECT 1
        FROM information_schema.statistics
        WHERE table_schema = DATABASE()
          AND table_name = 'ORDERS'
          AND index_name = 'idx_orders_orderdate'
    ),
    'ALTER TABLE ORDERS DROP INDEX idx_orders_orderdate',
    'DO 0'
);
PREPARE drop_orders_index_stmt FROM @drop_orders_index;
EXECUTE drop_orders_index_stmt;
DEALLOCATE PREPARE drop_orders_index_stmt;

ANALYZE TABLE REVIEW, ORDERS, PRODUCT, ORDERITEM;

-- Baseline: average rating by product, before adding the test indexes.
EXPLAIN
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
WHERE p.DepartmentID = (
    SELECT DepartmentID FROM DEPARTMENT WHERE Name = 'Computers'
);

-- Baseline: best-selling products from the last 30 days.
EXPLAIN
WITH ProductSales AS (
    SELECT
        oi.Product_ID,
        SUM(oi.Quantity) AS UnitsSold
    FROM ORDERITEM AS oi
    JOIN ORDERS AS o
        ON o.OrderID = oi.OrderID
    WHERE o.OrderDate >= CURDATE() - INTERVAL 30 DAY
    GROUP BY oi.Product_ID
)
SELECT
    p.Product_ID,
    p.Title,
    p.Short_Description,
    ps.UnitsSold
FROM ProductSales AS ps
JOIN PRODUCT AS p
    ON ps.Product_ID = p.Product_ID
ORDER BY ps.UnitsSold DESC
LIMIT 10;

-- Baseline execution plans and timings, before adding the test indexes.
EXPLAIN ANALYZE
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
WHERE p.DepartmentID = (
    SELECT DepartmentID FROM DEPARTMENT WHERE Name = 'Computers'
);

EXPLAIN ANALYZE
WITH ProductSales AS (
    SELECT
        oi.Product_ID,
        SUM(oi.Quantity) AS UnitsSold
    FROM ORDERITEM AS oi
    JOIN ORDERS AS o
        ON o.OrderID = oi.OrderID
    WHERE o.OrderDate >= CURDATE() - INTERVAL 30 DAY
    GROUP BY oi.Product_ID
)
SELECT
    p.Product_ID,
    p.Title,
    p.Short_Description,
    ps.UnitsSold
FROM ProductSales AS ps
JOIN PRODUCT AS p
    ON ps.Product_ID = p.Product_ID
ORDER BY ps.UnitsSold DESC
LIMIT 10;

-- Add the test indexes.
CREATE INDEX idx_review_product_rating
    ON REVIEW (Product_ID, Rating);

-- The composite index now supports the foreign key; remove the temporary
-- single-column index if this script had to create it.
SET @drop_review_fk_index = IF(
    EXISTS (
        SELECT 1
        FROM information_schema.statistics
        WHERE table_schema = DATABASE()
          AND table_name = 'REVIEW'
          AND index_name = 'idx_review_product_baseline'
    ),
    'ALTER TABLE REVIEW DROP INDEX idx_review_product_baseline',
    'DO 0'
);
PREPARE drop_review_fk_index_stmt FROM @drop_review_fk_index;
EXECUTE drop_review_fk_index_stmt;
DEALLOCATE PREPARE drop_review_fk_index_stmt;

CREATE INDEX idx_orders_orderdate
    ON ORDERS (OrderDate);

ANALYZE TABLE REVIEW, ORDERS, PRODUCT, ORDERITEM;

-- After: the same average-rating query.
EXPLAIN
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
WHERE p.DepartmentID = (
    SELECT DepartmentID FROM DEPARTMENT WHERE Name = 'Computers'
);

-- After: the same best-selling-products query.
EXPLAIN
WITH ProductSales AS (
    SELECT
        oi.Product_ID,
        SUM(oi.Quantity) AS UnitsSold
    FROM ORDERITEM AS oi
    JOIN ORDERS AS o
        ON o.OrderID = oi.OrderID
    WHERE o.OrderDate >= CURDATE() - INTERVAL 30 DAY
    GROUP BY oi.Product_ID
)
SELECT
    p.Product_ID,
    p.Title,
    p.Short_Description,
    ps.UnitsSold
FROM ProductSales AS ps
JOIN PRODUCT AS p
    ON ps.Product_ID = p.Product_ID
ORDER BY ps.UnitsSold DESC
LIMIT 10;

-- MySQL 8.0.18+: execute each query and show the actual plan and timing.
EXPLAIN ANALYZE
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
WHERE p.DepartmentID = (
    SELECT DepartmentID FROM DEPARTMENT WHERE Name = 'Computers'
);

EXPLAIN ANALYZE
WITH ProductSales AS (
    SELECT
        oi.Product_ID,
        SUM(oi.Quantity) AS UnitsSold
    FROM ORDERITEM AS oi
    JOIN ORDERS AS o
        ON o.OrderID = oi.OrderID
    WHERE o.OrderDate >= CURDATE() - INTERVAL 30 DAY
    GROUP BY oi.Product_ID
)
SELECT
    p.Product_ID,
    p.Title,
    p.Short_Description,
    ps.UnitsSold
FROM ProductSales AS ps
JOIN PRODUCT AS p
    ON ps.Product_ID = p.Product_ID
ORDER BY ps.UnitsSold DESC
LIMIT 10;

-- Execute the queries after EXPLAIN so their result rows are visible too.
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
WHERE p.DepartmentID = (
    SELECT DepartmentID FROM DEPARTMENT WHERE Name = 'Computers'
);

WITH ProductSales AS (
    SELECT
        oi.Product_ID,
        SUM(oi.Quantity) AS UnitsSold
    FROM ORDERITEM AS oi
    JOIN ORDERS AS o
        ON o.OrderID = oi.OrderID
    WHERE o.OrderDate >= CURDATE() - INTERVAL 30 DAY
    GROUP BY oi.Product_ID
)
SELECT
    p.Product_ID,
    p.Title,
    p.Short_Description,
    ps.UnitsSold
FROM ProductSales AS ps
JOIN PRODUCT AS p
    ON ps.Product_ID = p.Product_ID
ORDER BY ps.UnitsSold DESC
LIMIT 10;

-- Confirm the indexes exist after the script finishes.
SELECT
    TABLE_NAME,
    INDEX_NAME,
    NON_UNIQUE,
    SEQ_IN_INDEX,
    COLUMN_NAME,
    CARDINALITY,
    INDEX_TYPE
FROM information_schema.statistics
WHERE table_schema = DATABASE()
  AND LOWER(table_name) IN ('review', 'orders')
ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;
