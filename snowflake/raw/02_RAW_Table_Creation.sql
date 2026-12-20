USE DATABASE RETAIL_ANALYTICS_DB;
USE SCHEMA RETAIL_ANALYTICS_DB.RAW;

-- =========================================================
-- RAW TABLE CREATION
-- Create source-aligned tables for all Olist CSV files.
-- All columns use VARCHAR to preserve source values.
-- =========================================================

-- 01. CUSTOMERS
CREATE TABLE IF NOT EXISTS
    RETAIL_ANALYTICS_DB.RAW.RAW_CUSTOMERS (
        customer_id VARCHAR,
        customer_unique_id VARCHAR,
        customer_zip_code_prefix VARCHAR,
        customer_city VARCHAR,
        customer_state VARCHAR
);

-- 02. GEOLOCATION
CREATE TABLE IF NOT EXISTS RETAIL_ANALYTICS_DB.RAW.RAW_GEOLOCATION (
    geolocation_zip_code_prefix VARCHAR,
    geolocation_lat VARCHAR,
    geolocation_lng VARCHAR,
    geolocation_city VARCHAR,
    geolocation_state VARCHAR
);

-- 03. ORDER ITEMS
CREATE TABLE IF NOT EXISTS RETAIL_ANALYTICS_DB.RAW.RAW_ORDER_ITEMS (
    order_id VARCHAR,
    order_item_id VARCHAR,
    product_id VARCHAR,
    seller_id VARCHAR,
    shipping_limit_date VARCHAR,
    price VARCHAR,
    freight_value VARCHAR
);

-- 04. ORDER PAYMENTS
CREATE TABLE IF NOT EXISTS RETAIL_ANALYTICS_DB.RAW.RAW_ORDER_PAYMENTS (
    order_id VARCHAR,
    payment_sequential VARCHAR,
    payment_type VARCHAR,
    payment_installments VARCHAR,
    payment_value VARCHAR
);

-- 05. ORDER REVIEWS
CREATE TABLE IF NOT EXISTS RETAIL_ANALYTICS_DB.RAW.RAW_ORDER_REVIEWS (
    review_id VARCHAR,
    order_id VARCHAR,
    review_score VARCHAR,
    review_comment_title VARCHAR,
    review_comment_message VARCHAR,
    review_creation_date VARCHAR,
    review_answer_timestamp VARCHAR
);

-- 06. ORDERS
CREATE TABLE IF NOT EXISTS RETAIL_ANALYTICS_DB.RAW.RAW_ORDERS (
    order_id VARCHAR,
    customer_id VARCHAR,
    order_status VARCHAR,
    order_purchase_timestamp VARCHAR,
    order_approved_at VARCHAR,
    order_delivered_carrier_date VARCHAR,
    order_delivered_customer_date VARCHAR,
    order_estimated_delivery_date VARCHAR
);

-- 07. PRODUCTS
CREATE TABLE IF NOT EXISTS RETAIL_ANALYTICS_DB.RAW.RAW_PRODUCTS (
    product_id VARCHAR,
    product_category_name VARCHAR,
    product_name_lenght VARCHAR,
    product_description_lenght VARCHAR,
    product_photos_qty VARCHAR,
    product_weight_g VARCHAR,
    product_length_cm VARCHAR,
    product_height_cm VARCHAR,
    product_width_cm VARCHAR
);

-- 08. SELLERS
CREATE TABLE IF NOT EXISTS RETAIL_ANALYTICS_DB.RAW.RAW_SELLERS (
    seller_id VARCHAR,
    seller_zip_code_prefix VARCHAR,
    seller_city VARCHAR,
    seller_state VARCHAR
);

-- 09. CATEGORY TRANSLATION
CREATE TABLE IF NOT EXISTS RETAIL_ANALYTICS_DB.RAW.RAW_CATEGORY_TRANSLATION (
    product_category_name VARCHAR,
    product_category_name_english VARCHAR
);

-- Verify that all 9 tables are created successfully
SHOW TABLES IN SCHEMA RETAIL_ANALYTICS_DB.RAW;