-- =========================================================
-- 01. DATABASE AND SCHEMA SETUP
-- Set the active database and create the three data layers.
-- =========================================================

USE DATABASE RETAIL_ANALYTICS_DB;
USE SCHEMA RETAIL_ANALYTICS_DB.RAW;

CREATE SCHEMA IF NOT EXISTS RAW;
CREATE SCHEMA IF NOT EXISTS STAGING;
CREATE SCHEMA IF NOT EXISTS MART;

SHOW SCHEMAS IN DATABASE RETAIL_ANALYTICS_DB;

-- =========================================================
-- 02. CSV FILE FORMAT
-- Define how Snowflake should interpret the source CSV files.
-- =========================================================

CREATE OR REPLACE FILE FORMAT
    RETAIL_ANALYTICS_DB.RAW.OLIST_CSV_FORMAT

TYPE = CSV
FIELD_DELIMITER = ','
SKIP_HEADER = 1
FIELD_OPTIONALLY_ENCLOSED_BY = '"'
NULL_IF = ('', 'NULL', 'null')
EMPTY_FIELD_AS_NULL = TRUE
ENCODING = 'UTF8';

-- Verify the CSV file format configuration.
SHOW FILE FORMATS IN SCHEMA RETAIL_ANALYTICS_DB.RAW;

-- =========================================================
-- 03. INTERNAL STAGE
-- Create a Snowflake internal stage to store source CSV files.
-- =========================================================

CREATE STAGE IF NOT EXISTS
    RETAIL_ANALYTICS_DB.RAW.OLIST_RAW_STAGE
    FILE_FORMAT = RETAIL_ANALYTICS_DB.RAW.OLIST_CSV_FORMAT;

-- Verify the stage configuration.
SHOW STAGES IN SCHEMA RETAIL_ANALYTICS_DB.RAW;

-- =========================================================
-- 04. SOURCE FILE VERIFICATION
-- List files uploaded to the internal stage.
-- =========================================================

LIST @RETAIL_ANALYTICS_DB.RAW.OLIST_RAW_STAGE;