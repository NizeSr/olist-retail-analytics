-- =========================================================
-- MART AGGREGATION TABLES
-- Create pre-aggregated sales data for Power BI.
-- =========================================================

USE DATABASE RETAIL_ANALYTICS_DB;
USE SCHEMA MART;

-- =========================================================
-- Step 1: Create AGG_SALES
-- Source: MART.FACT_SALES
-- Target: MART.AGG_SALES
-- Grain: One row per purchase date, product and seller.
-- =========================================================

CREATE OR REPLACE TABLE AGG_SALES AS

SELECT
    PURCHASE_DATE_KEY,
    PRODUCT_ID,
    SELLER_ID,

    SUM(PRODUCT_PRICE) AS TOTAL_SALES,
    SUM(SHIPPING_FEE) AS TOTAL_SHIPPING,
    COUNT(*) AS TOTAL_ORDER_ITEMS

FROM FACT_SALES

GROUP BY
    PURCHASE_DATE_KEY,
    PRODUCT_ID,
    SELLER_ID;

-- =========================================================
-- Step 2: Validate AGG_SALES
-- =========================================================

SELECT
    COUNT(*) AS TOTAL_ROWS,
    COUNT(DISTINCT PURCHASE_DATE_KEY) AS DISTINCT_DATES,
    SUM(TOTAL_SALES) AS TOTAL_SALES,
    SUM(TOTAL_SHIPPING) AS TOTAL_SHIPPING,
    SUM(TOTAL_ORDER_ITEMS) AS TOTAL_ORDER_ITEMS
FROM AGG_SALES;
