-- =========================================================
-- RAW DATA LOAD
-- Load the original Olist CSV files into Snowflake RAW tables.
-- All source columns and records are retained without transformation.
-- =========================================================

USE DATABASE RETAIL_ANALYTICS_DB;
USE SCHEMA RETAIL_ANALYTICS_DB.RAW;

-- ---------------------------------------------------------
-- 1. Load customer data into RAW_CUSTOMERS.
-- This table contains customer identifiers and location information.
-- ---------------------------------------------------------
COPY INTO RETAIL_ANALYTICS_DB.RAW.RAW_CUSTOMERS
FROM @RETAIL_ANALYTICS_DB.RAW.OLIST_RAW_STAGE
FILES = ('olist_customers_dataset.csv')
FILE_FORMAT = (
    FORMAT_NAME = RETAIL_ANALYTICS_DB.RAW.OLIST_CSV_FORMAT
)
ON_ERROR = 'ABORT_STATEMENT';

-- ---------------------------------------------------------
-- 2. Load geolocation data into RAW_GEOLOCATION.
-- This table contains ZIP code coordinates and location data.
-- ---------------------------------------------------------
COPY INTO RETAIL_ANALYTICS_DB.RAW.RAW_GEOLOCATION
FROM @RETAIL_ANALYTICS_DB.RAW.OLIST_RAW_STAGE
FILES = ('olist_geolocation_dataset.csv')
FILE_FORMAT = (
    FORMAT_NAME = RETAIL_ANALYTICS_DB.RAW.OLIST_CSV_FORMAT
)
ON_ERROR = 'ABORT_STATEMENT';


-- ---------------------------------------------------------
-- 3. Load order item data into RAW_ORDER_ITEMS.
-- This table contains products and sellers associated with orders.
-- ---------------------------------------------------------
COPY INTO RETAIL_ANALYTICS_DB.RAW.RAW_ORDER_ITEMS
FROM @RETAIL_ANALYTICS_DB.RAW.OLIST_RAW_STAGE
FILES = ('olist_order_items_dataset.csv')
FILE_FORMAT = (
    FORMAT_NAME = RETAIL_ANALYTICS_DB.RAW.OLIST_CSV_FORMAT
)
ON_ERROR = 'ABORT_STATEMENT';


-- ---------------------------------------------------------
-- 4. Load payment data into RAW_ORDER_PAYMENTS.
-- This table contains payment records associated with orders.
-- ---------------------------------------------------------
COPY INTO RETAIL_ANALYTICS_DB.RAW.RAW_ORDER_PAYMENTS
FROM @RETAIL_ANALYTICS_DB.RAW.OLIST_RAW_STAGE
FILES = ('olist_order_payments_dataset.csv')
FILE_FORMAT = (
    FORMAT_NAME = RETAIL_ANALYTICS_DB.RAW.OLIST_CSV_FORMAT
)
ON_ERROR = 'ABORT_STATEMENT';


-- ---------------------------------------------------------
-- 5. Load review data into RAW_ORDER_REVIEWS.
-- This table preserves the original customer review records.
-- ---------------------------------------------------------
COPY INTO RETAIL_ANALYTICS_DB.RAW.RAW_ORDER_REVIEWS
FROM @RETAIL_ANALYTICS_DB.RAW.OLIST_RAW_STAGE
FILES = ('olist_order_reviews_dataset.csv')
FILE_FORMAT = (
    FORMAT_NAME = RETAIL_ANALYTICS_DB.RAW.OLIST_CSV_FORMAT
)
ON_ERROR = 'ABORT_STATEMENT';


-- ---------------------------------------------------------
-- 6. Load order data into RAW_ORDERS.
-- This table contains order status and order lifecycle timestamps.
-- ---------------------------------------------------------
COPY INTO RETAIL_ANALYTICS_DB.RAW.RAW_ORDERS
FROM @RETAIL_ANALYTICS_DB.RAW.OLIST_RAW_STAGE
FILES = ('olist_orders_dataset.csv')
FILE_FORMAT = (
    FORMAT_NAME = RETAIL_ANALYTICS_DB.RAW.OLIST_CSV_FORMAT
)
ON_ERROR = 'ABORT_STATEMENT';


-- ---------------------------------------------------------
-- 7. Load product data into RAW_PRODUCTS.
-- This table contains product attributes and physical dimensions.
-- ---------------------------------------------------------
COPY INTO RETAIL_ANALYTICS_DB.RAW.RAW_PRODUCTS
FROM @RETAIL_ANALYTICS_DB.RAW.OLIST_RAW_STAGE
FILES = ('olist_products_dataset.csv')
FILE_FORMAT = (
    FORMAT_NAME = RETAIL_ANALYTICS_DB.RAW.OLIST_CSV_FORMAT
)
ON_ERROR = 'ABORT_STATEMENT';


-- ---------------------------------------------------------
-- 8. Load seller data into RAW_SELLERS.
-- This table contains seller identifiers and location information.
-- ---------------------------------------------------------
COPY INTO RETAIL_ANALYTICS_DB.RAW.RAW_SELLERS
FROM @RETAIL_ANALYTICS_DB.RAW.OLIST_RAW_STAGE
FILES = ('olist_sellers_dataset.csv')
FILE_FORMAT = (
    FORMAT_NAME = RETAIL_ANALYTICS_DB.RAW.OLIST_CSV_FORMAT
)
ON_ERROR = 'ABORT_STATEMENT';


-- ---------------------------------------------------------
-- 9. Load product category translations into RAW_CATEGORY_TRANSLATION.
-- This table maps original Portuguese category names to English names.
-- ---------------------------------------------------------
COPY INTO RETAIL_ANALYTICS_DB.RAW.RAW_CATEGORY_TRANSLATION
FROM @RETAIL_ANALYTICS_DB.RAW.OLIST_RAW_STAGE
FILES = ('product_category_name_translation.csv')
FILE_FORMAT = (
    FORMAT_NAME = RETAIL_ANALYTICS_DB.RAW.OLIST_CSV_FORMAT
)
ON_ERROR = 'ABORT_STATEMENT';

-- =========================================================
-- DATA LOAD VERIFICATION
-- Verify the number of records loaded into all RAW tables.
-- =========================================================

SELECT 'RAW_CUSTOMERS' AS TABLE_NAME, COUNT(*) AS TOTAL_ROWS
FROM RETAIL_ANALYTICS_DB.RAW.RAW_CUSTOMERS

UNION ALL

SELECT 'RAW_GEOLOCATION', COUNT(*)
FROM RETAIL_ANALYTICS_DB.RAW.RAW_GEOLOCATION

UNION ALL

SELECT 'RAW_ORDER_ITEMS', COUNT(*)
FROM RETAIL_ANALYTICS_DB.RAW.RAW_ORDER_ITEMS

UNION ALL

SELECT 'RAW_ORDER_PAYMENTS', COUNT(*)
FROM RETAIL_ANALYTICS_DB.RAW.RAW_ORDER_PAYMENTS

UNION ALL

SELECT 'RAW_ORDER_REVIEWS', COUNT(*)
FROM RETAIL_ANALYTICS_DB.RAW.RAW_ORDER_REVIEWS

UNION ALL

SELECT 'RAW_ORDERS', COUNT(*)
FROM RETAIL_ANALYTICS_DB.RAW.RAW_ORDERS

UNION ALL

SELECT 'RAW_PRODUCTS', COUNT(*)
FROM RETAIL_ANALYTICS_DB.RAW.RAW_PRODUCTS

UNION ALL

SELECT 'RAW_SELLERS', COUNT(*)
FROM RETAIL_ANALYTICS_DB.RAW.RAW_SELLERS

UNION ALL

SELECT 'RAW_CATEGORY_TRANSLATION', COUNT(*)
FROM RETAIL_ANALYTICS_DB.RAW.RAW_CATEGORY_TRANSLATION

ORDER BY TABLE_NAME;
