-- =========================================================
-- MART DIMENSION TABLES
-- Create dimensional tables from STAGING data.
-- =========================================================

USE DATABASE RETAIL_ANALYTICS_DB;
USE SCHEMA RETAIL_ANALYTICS_DB.MART;


-- =========================================================
-- Step 1: Create DimCustomer
-- Source: RETAIL_ANALYTICS_DB.STAGING.STG_CUSTOMERS
-- Target: RETAIL_ANALYTICS_DB.MART.DIM_CUSTOMER
-- Grain: One row per customer record.
-- Primary Key: CUSTOMER_ID (Business Key)
-- =========================================================

CREATE OR REPLACE TABLE DIM_CUSTOMER AS

SELECT
    CUSTOMER_ID,
    CUSTOMER_UNIQUE_ID,
    CUSTOMER_ZIP_CODE_PREFIX AS ZIP_CODE,
    CUSTOMER_CITY AS CITY,
    CUSTOMER_STATE AS STATE

FROM RETAIL_ANALYTICS_DB.STAGING.STG_CUSTOMERS;

-- =========================================================
-- Step 2: Create DimProduct
-- Source: RETAIL_ANALYTICS_DB.STAGING.STG_PRODUCTS
-- Target: RETAIL_ANALYTICS_DB.MART.DIM_PRODUCT
-- Grain: One row per product.
-- Primary Key: PRODUCT_ID (Business Key)
-- =========================================================

CREATE OR REPLACE TABLE DIM_PRODUCT AS

SELECT
    PRODUCT_ID,
    PRODUCT_CATEGORY_NAME

FROM RETAIL_ANALYTICS_DB.STAGING.STG_PRODUCTS;

-- =========================================================
-- Step 3: Create DimSeller
-- Source: RETAIL_ANALYTICS_DB.STAGING.STG_SELLERS
-- Target: RETAIL_ANALYTICS_DB.MART.DIM_SELLER
-- Grain: One row per seller.
-- Primary Key: SELLER_ID (Business Key)
-- =========================================================

CREATE OR REPLACE TABLE DIM_SELLER AS

SELECT
    SELLER_ID,
    SELLER_ZIP_CODE_PREFIX AS ZIP_CODE,
    SELLER_CITY AS CITY,
    SELLER_STATE AS STATE

FROM RETAIL_ANALYTICS_DB.STAGING.STG_SELLERS;

-- =========================================================
-- Step 4: Create DimDate
-- Source: STAGING.STG_ORDERS
--         STAGING.STG_ORDER_ITEMS
-- Target: MART.DIM_DATE
-- Grain: One row per calendar date.
-- Primary Key: DATE_KEY (YYYYMMDD)
-- =========================================================

CREATE OR REPLACE TABLE DIM_DATE AS

WITH SOURCE_DATES AS (

    SELECT ORDER_PURCHASE_TIMESTAMP::DATE AS FULL_DATE
    FROM RETAIL_ANALYTICS_DB.STAGING.STG_ORDERS

    UNION ALL

    SELECT ORDER_APPROVED_AT::DATE
    FROM RETAIL_ANALYTICS_DB.STAGING.STG_ORDERS

    UNION ALL

    SELECT ORDER_DELIVERED_CARRIER_DATE::DATE
    FROM RETAIL_ANALYTICS_DB.STAGING.STG_ORDERS

    UNION ALL

    SELECT ORDER_DELIVERED_CUSTOMER_DATE::DATE
    FROM RETAIL_ANALYTICS_DB.STAGING.STG_ORDERS

    UNION ALL

    SELECT ORDER_ESTIMATED_DELIVERY_DATE::DATE
    FROM RETAIL_ANALYTICS_DB.STAGING.STG_ORDERS

    UNION ALL

    SELECT SHIPPING_LIMIT_DATE::DATE
    FROM RETAIL_ANALYTICS_DB.STAGING.STG_ORDER_ITEMS

),

DATE_RANGE AS (

    SELECT
        MIN(FULL_DATE) AS MIN_DATE,
        MAX(FULL_DATE) AS MAX_DATE
    FROM SOURCE_DATES
    WHERE FULL_DATE IS NOT NULL

),

CALENDAR AS (

    SELECT
        DATEADD(
            DAY,
            SEQ4(),
            MIN_DATE
        )::DATE AS FULL_DATE

    FROM DATE_RANGE,
         TABLE(GENERATOR(ROWCOUNT => 5000))

    WHERE DATEADD(DAY, SEQ4(), MIN_DATE) <= MAX_DATE

)

SELECT
    TO_NUMBER(TO_CHAR(FULL_DATE, 'YYYYMMDD')) AS DATE_KEY,
    FULL_DATE,
    DAY(FULL_DATE) AS DAY,
    MONTH(FULL_DATE) AS MONTH,
    MONTHNAME(FULL_DATE) AS MONTH_NAME,
    QUARTER(FULL_DATE) AS QUARTER,
    YEAR(FULL_DATE) AS YEAR,
    DAYOFWEEKISO(FULL_DATE) AS DAY_OF_WEEK,
    DAYNAME(FULL_DATE) AS DAY_NAME

FROM CALENDAR;

-- =========================================================
-- Validate DimDate
-- Check date range, row count and duplicate date keys.
-- =========================================================

SELECT
    COUNT(*) AS TOTAL_DATES,
    MIN(FULL_DATE) AS MIN_DATE,
    MAX(FULL_DATE) AS MAX_DATE,
    COUNT(DISTINCT DATE_KEY) AS DISTINCT_DATE_KEYS,
    COUNT(*) - COUNT(DISTINCT DATE_KEY) AS DUPLICATE_DATE_KEYS
FROM RETAIL_ANALYTICS_DB.MART.DIM_DATE;