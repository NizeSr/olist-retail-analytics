-- RAW DATA QUALITY ASSESSMENT
-- No source data is modified in this step.

USE DATABASE RETAIL_ANALYTICS_DB;
USE SCHEMA RETAIL_ANALYTICS_DB.RAW;

-- =========================================================
-- Step 1: Check NULL values in key columns.
-- This assessment identifies missing identifiers that may affect joins and downstream dimensional modelling.
-- =========================================================

SELECT
    'RAW_CUSTOMERS' AS TABLE_NAME,
    'CUSTOMER_ID' AS COLUMN_NAME,
    COUNT_IF(CUSTOMER_ID IS NULL) AS NULL_COUNT
FROM RAW_CUSTOMERS

UNION ALL

SELECT
    'RAW_CUSTOMERS',
    'CUSTOMER_UNIQUE_ID',
    COUNT_IF(CUSTOMER_UNIQUE_ID IS NULL)
FROM RAW_CUSTOMERS

UNION ALL

SELECT
    'RAW_ORDERS',
    'ORDER_ID',
    COUNT_IF(ORDER_ID IS NULL)
FROM RAW_ORDERS

UNION ALL

SELECT
    'RAW_ORDERS',
    'CUSTOMER_ID',
    COUNT_IF(CUSTOMER_ID IS NULL)
FROM RAW_ORDERS

UNION ALL

SELECT
    'RAW_ORDER_ITEMS',
    'ORDER_ID',
    COUNT_IF(ORDER_ID IS NULL)
FROM RAW_ORDER_ITEMS

UNION ALL

SELECT
    'RAW_ORDER_ITEMS',
    'PRODUCT_ID',
    COUNT_IF(PRODUCT_ID IS NULL)
FROM RAW_ORDER_ITEMS

UNION ALL

SELECT
    'RAW_ORDER_ITEMS',
    'SELLER_ID',
    COUNT_IF(SELLER_ID IS NULL)
FROM RAW_ORDER_ITEMS

UNION ALL

SELECT
    'RAW_ORDER_PAYMENTS',
    'ORDER_ID',
    COUNT_IF(ORDER_ID IS NULL)
FROM RAW_ORDER_PAYMENTS

UNION ALL

SELECT
    'RAW_ORDER_REVIEWS',
    'ORDER_ID',
    COUNT_IF(ORDER_ID IS NULL)
FROM RAW_ORDER_REVIEWS

UNION ALL

SELECT
    'RAW_PRODUCTS',
    'PRODUCT_ID',
    COUNT_IF(PRODUCT_ID IS NULL)
FROM RAW_PRODUCTS

UNION ALL

SELECT
    'RAW_SELLERS',
    'SELLER_ID',
    COUNT_IF(SELLER_ID IS NULL)
FROM RAW_SELLERS

ORDER BY TABLE_NAME, COLUMN_NAME;

-- =========================================================
-- Step 2: Check duplicate business keys.
-- Each table is checked according to its expected grain.
-- A duplicate key indicates more than one record for the same business key.
-- =========================================================

-- 1. Customers: one record per customer_id.
SELECT
    'RAW_CUSTOMERS' AS TABLE_NAME,
    'CUSTOMER_ID' AS BUSINESS_KEY,
    COUNT(*) AS DUPLICATE_KEY_COUNT
FROM (
    SELECT CUSTOMER_ID
    FROM RAW_CUSTOMERS
    GROUP BY CUSTOMER_ID
    HAVING COUNT(*) > 1
)

UNION ALL

-- 2. Orders: one record per order_id.
SELECT
    'RAW_ORDERS',
    'ORDER_ID',
    COUNT(*)
FROM (
    SELECT ORDER_ID
    FROM RAW_ORDERS
    GROUP BY ORDER_ID
    HAVING COUNT(*) > 1
)

UNION ALL

-- 3. Order Items: one record per order_id + order_item_id.
SELECT
    'RAW_ORDER_ITEMS',
    'ORDER_ID + ORDER_ITEM_ID',
    COUNT(*)
FROM (
    SELECT ORDER_ID, ORDER_ITEM_ID
    FROM RAW_ORDER_ITEMS
    GROUP BY ORDER_ID, ORDER_ITEM_ID
    HAVING COUNT(*) > 1
)

UNION ALL

-- 4. Products: one record per product_id.
SELECT
    'RAW_PRODUCTS',
    'PRODUCT_ID',
    COUNT(*)
FROM (
    SELECT PRODUCT_ID
    FROM RAW_PRODUCTS
    GROUP BY PRODUCT_ID
    HAVING COUNT(*) > 1
)

UNION ALL

-- 5. Sellers: one record per seller_id.
SELECT
    'RAW_SELLERS',
    'SELLER_ID',
    COUNT(*)
FROM (
    SELECT SELLER_ID
    FROM RAW_SELLERS
    GROUP BY SELLER_ID
    HAVING COUNT(*) > 1
)

UNION ALL

-- 6. Payments: one record per order_id + payment_sequential.
SELECT
    'RAW_ORDER_PAYMENTS',
    'ORDER_ID + PAYMENT_SEQUENTIAL',
    COUNT(*)
FROM (
    SELECT ORDER_ID, PAYMENT_SEQUENTIAL
    FROM RAW_ORDER_PAYMENTS
    GROUP BY ORDER_ID, PAYMENT_SEQUENTIAL
    HAVING COUNT(*) > 1
)

UNION ALL

-- 7. Reviews: one record per review_id + order_id.
SELECT
    'RAW_ORDER_REVIEWS',
    'REVIEW_ID + ORDER_ID',
    COUNT(*)
FROM (
    SELECT REVIEW_ID, ORDER_ID
    FROM RAW_ORDER_REVIEWS
    GROUP BY REVIEW_ID, ORDER_ID
    HAVING COUNT(*) > 1
)

UNION ALL

-- 8. Category Translation: one record per product_category_name.
SELECT
    'RAW_CATEGORY_TRANSLATION',
    'PRODUCT_CATEGORY_NAME',
    COUNT(*)
FROM (
    SELECT PRODUCT_CATEGORY_NAME
    FROM RAW_CATEGORY_TRANSLATION
    GROUP BY PRODUCT_CATEGORY_NAME
    HAVING COUNT(*) > 1
)

ORDER BY TABLE_NAME;


-- =========================================================
-- Step 3: Referential Integrity Check
-- Identify orphan records where foreign keys do not have matching records in their parent tables.
-- =========================================================

-- ---------------------------------------------------------
-- 1. Orders -> Customers
-- ---------------------------------------------------------

SELECT
    'ORDERS -> CUSTOMERS' AS RELATIONSHIP,
    COUNT(*) AS ORPHAN_COUNT
FROM RAW_ORDERS O
LEFT JOIN RAW_CUSTOMERS C
    ON O.CUSTOMER_ID = C.CUSTOMER_ID
WHERE C.CUSTOMER_ID IS NULL

UNION ALL

-- ---------------------------------------------------------
-- 2. Order Items -> Orders
-- ---------------------------------------------------------

SELECT
    'ORDER_ITEMS -> ORDERS',
    COUNT(*)
FROM RAW_ORDER_ITEMS I
LEFT JOIN RAW_ORDERS O
    ON I.ORDER_ID = O.ORDER_ID
WHERE O.ORDER_ID IS NULL

UNION ALL

-- ---------------------------------------------------------
-- 3. Order Items -> Products
-- ---------------------------------------------------------

SELECT
    'ORDER_ITEMS -> PRODUCTS',
    COUNT(*)
FROM RAW_ORDER_ITEMS I
LEFT JOIN RAW_PRODUCTS P
    ON I.PRODUCT_ID = P.PRODUCT_ID
WHERE P.PRODUCT_ID IS NULL

UNION ALL

-- ---------------------------------------------------------
-- 4. Order Items -> Sellers
-- ---------------------------------------------------------

SELECT
    'ORDER_ITEMS -> SELLERS',
    COUNT(*)
FROM RAW_ORDER_ITEMS I
LEFT JOIN RAW_SELLERS S
    ON I.SELLER_ID = S.SELLER_ID
WHERE S.SELLER_ID IS NULL

UNION ALL

-- ---------------------------------------------------------
-- 5. Order Payments -> Orders
-- ---------------------------------------------------------

SELECT
    'ORDER_PAYMENTS -> ORDERS',
    COUNT(*)
FROM RAW_ORDER_PAYMENTS P
LEFT JOIN RAW_ORDERS O
    ON P.ORDER_ID = O.ORDER_ID
WHERE O.ORDER_ID IS NULL

UNION ALL

-- ---------------------------------------------------------
-- 6. Order Reviews -> Orders
-- ---------------------------------------------------------

SELECT
    'ORDER_REVIEWS -> ORDERS',
    COUNT(*)
FROM RAW_ORDER_REVIEWS R
LEFT JOIN RAW_ORDERS O
    ON R.ORDER_ID = O.ORDER_ID
WHERE O.ORDER_ID IS NULL

ORDER BY RELATIONSHIP;

-- =========================================================
-- Step 4: Business Data Validation
-- Perform basic checks on business-critical data.
-- Data type conversion is temporary and only used for validation.
-- =========================================================

-- =========================================================
-- Step 4.1: Validate sales and freight values.
-- Negative values may affect sales and freight calculations.
-- =========================================================

SELECT
    'RAW_ORDER_ITEMS' AS TABLE_NAME,
    'PRICE' AS COLUMN_NAME,
    COUNT_IF(TRY_TO_DECIMAL(PRICE, 18, 2) < 0) AS NEGATIVE_COUNT,
    COUNT_IF(TRY_TO_DECIMAL(PRICE, 18, 2) = 0) AS ZERO_COUNT
FROM RAW_ORDER_ITEMS

UNION ALL

SELECT
    'RAW_ORDER_ITEMS',
    'FREIGHT_VALUE',
    COUNT_IF(TRY_TO_DECIMAL(FREIGHT_VALUE, 18, 2) < 0),
    COUNT_IF(TRY_TO_DECIMAL(FREIGHT_VALUE, 18, 2) = 0)
FROM RAW_ORDER_ITEMS

UNION ALL

SELECT
    'RAW_ORDER_PAYMENTS',
    'PAYMENT_VALUE',
    COUNT_IF(TRY_TO_DECIMAL(PAYMENT_VALUE, 18, 2) < 0),
    COUNT_IF(TRY_TO_DECIMAL(PAYMENT_VALUE, 18, 2) = 0)
FROM RAW_ORDER_PAYMENTS;

-- =========================================================
-- Step 4.2: Review order status distribution.
-- Identify the available order statuses and their volumes.
-- =========================================================

SELECT
    ORDER_STATUS,
    COUNT(*) AS ORDER_COUNT
FROM RAW_ORDERS
GROUP BY ORDER_STATUS
ORDER BY ORDER_COUNT DESC;