# Olist Retail Analytics

An end-to-end retail data engineering and business intelligence project built with **Snowflake**, **Power BI**, and a **Microsoft Fabric App**. The project transforms the Olist Brazilian E-Commerce dataset into an analytics-ready dimensional model, optimizes report performance with an aggregation table, and presents business insights through an interactive dashboard.

## Project Overview

The solution demonstrates a retail analytics workflow from raw data ingestion to business-facing reporting:

1. Load source data into Snowflake's `RAW` layer.
2. Clean and transform the data into the `STAGING` layer.
3. Build dimensional and fact tables in the `MART` layer.
4. Connect Power BI to the Snowflake data warehouse and build a semantic model.
5. Use an Import aggregation table with a DirectQuery detail table to improve report query performance.
6. Build and deploy an interactive Fabric application using React, Vite, and Rayfin, connected to the Power BI semantic model.

## Architecture

```text
Olist Brazilian E-Commerce Dataset
              |
              v
      Snowflake Data Warehouse
              |
       +------+------+
       |      |      |
       v      v      v
      RAW -> STAGING -> MART
                       |
             +---------+---------+
             |                   |
             v                   v
       Power BI Semantic Model   Fabric App
             |                   ^
             |                   |
       Import Aggregation        |
       + DirectQuery Detail      |
             |                   |
             +---- Rayfin -------+
```

### Technology Stack

| Area | Technology |
|---|---|
| Data source | Olist Brazilian E-Commerce dataset |
| Cloud data warehouse | Snowflake |
| Data transformation | Snowflake SQL |
| Data modeling | Dimensional modeling / Star Schema |
| BI and semantic model | Microsoft Power BI |
| Application | React, TypeScript, Vite |
| Fabric integration | Microsoft Fabric, Rayfin connector |
| Source control | Git and GitHub |

## Data Warehouse

The Snowflake database used for this project is `RETAIL_ANALYTICS_DB`, organized into three schemas:

- **RAW** — source data loaded with minimal transformation.
- **STAGING** — cleaned and standardized data prepared for modeling.
- **MART** — analytics-ready fact and dimension tables.

### SQL Scripts

Run the scripts in the following sequence, after configuring the Snowflake database and source file locations for your environment.

| Script | Layer | Purpose |
|---|---|---|
| `01_RAW_Setup_and_File_Format.sql` | RAW | Set up the RAW layer and file formats |
| `02_RAW_Table_Creation.sql` | RAW | Create raw source tables |
| `03_RAW_Data_Load.sql` | RAW | Load source data into RAW |
| `04_RAW_Data_Quality_Assessment.sql` | RAW | Assess source data quality |
| `05_STAGING_Transformation.sql` | STAGING | Clean and transform source data |
| `06_MART_Dimension_Tables.sql` | MART | Create dimension tables |
| `07_MART_Fact_Tables.sql` | MART | Create fact tables |
| `08_MART_Aggregation_Tables.sql` | MART | Create the pre-aggregated `AGG_SALES` table |

### Dimensional Model

The MART layer contains the following analytical tables:

**Fact tables**

| Table | Grain / purpose |
|---|---|
| `FACT_SALES` | One row per order item; supports product-level sales analysis |
| `FACT_ORDERS` | One row per order; supports order-level metrics and status analysis |
| `FACT_PAYMENTS` | One row per payment record; supports payment analysis |
| `AGG_SALES` | Pre-aggregated sales by purchase date, product, and seller |

**Dimension tables**

- `DIM_CUSTOMER`
- `DIM_PRODUCT`
- `DIM_SELLER`
- `DIM_DATE`

`FACT_SALES` is modeled at order-item grain. `FACT_ORDERS` and `FACT_PAYMENTS` retain their own grains so that order-level and payment-level measures are not mixed with item-level measures.

## Power BI

The Power BI report is included at:

[`powerbi/PowerBIAssignment.pbix`](powerbi/PowerBIAssignment.pbix)

The Power BI report contains two pages:

1. **Snowflake Overview** — platform overview, architecture, business problems addressed, benefits, and key capabilities.
2. **Performance & Aggregation Analysis** — aggregation model setup, monthly sales comparison, and Performance Analyzer evidence.

The interactive **Retail Analytics Dashboard** is a separate Microsoft Fabric App, documented in the [Fabric Application](#fabric-application) section below.

### Aggregation and Composite Model

The performance test compares:

- **Aggregation (Import):** `AGG_SALES`, containing pre-aggregated sales data.
- **Detail (DirectQuery):** `FACT_SALES`, retaining transaction-level detail.

The model uses a composite approach so eligible summary queries can be served from the Import aggregation while detailed queries can still reach the Snowflake detail table through DirectQuery.

In the recorded Performance Analyzer test, the visual duration was approximately **40 ms for the aggregation query** and **151 ms for the DirectQuery comparison** (about **73.5% lower observed duration** in that test). This is a single test observation, not a guaranteed performance improvement for every query or environment.

## Fabric Application

The interactive Retail Analytics application is built with React, TypeScript, and Vite. It connects to the Power BI semantic model through Rayfin and is deployed as a Microsoft Fabric App.

**Deployed application:** [Open Retail Analytics App](https://new-grass-4eb1186064-southeastasia.webapp.fabricapps.net)

### Dashboard Features

- Year filter: All Years, 2016, 2017, and 2018.
- Month filter: All Months or an individual month.
- **Total Sales** — sum of product sales (`PRODUCT_PRICE`), excluding shipping fees.
- **Total Orders** — distinct order count.
- **Average Order Value (AOV)** — Total Sales divided by Total Orders.
- **Delivery Rate** — Delivered Orders divided by Total Orders; only the `Delivered` status is counted as delivered.
- Monthly Sales Trend.
- Order Status Distribution.

The dashboard's default all-period values include approximately:

| Metric | Value |
|---|---:|
| Total Sales | R$ 13,591,644 |
| Total Orders | 99,441 |
| Average Order Value | R$ 137 |
| Delivery Rate | 97.02% |

Values are rounded for display. Filters change the reporting period and corresponding metrics.

## Repository Structure

```text
.
├── packages/
│   ├── data/
│   ├── frontend/
│   │   └── src/
│   └── shared/
├── powerbi/
│   └── PowerBIAssignment.pbix
├── rayfin/
│   ├── connectors/
│   │   └── powerbiassignment/
│   │       └── schema.ts
│   └── rayfin.yml
├── snowflake/
│   ├── raw/
│   │   ├── 01_RAW_Setup_and_File_Format.sql
│   │   ├── 02_RAW_Table_Creation.sql
│   │   ├── 03_RAW_Data_Load.sql
│   │   └── 04_RAW_Data_Quality_Assessment.sql
│   ├── staging/
│   │   └── 05_STAGING_Transformation.sql
│   └── mart/
│       ├── 06_MART_Dimension_Tables.sql
│       ├── 07_MART_Fact_Tables.sql
│       └── 08_MART_Aggregation_Tables.sql
├── .gitignore
├── package.json
└── README.md
```

## Run the Fabric App Locally

### Prerequisites

- Node.js version supported by the Rayfin project configuration.
- npm.
- Access to the Microsoft Fabric workspace and the Power BI semantic model used by the app.
- Rayfin authentication and connector configuration for your own environment.

### Setup

From the repository root:

```bash
npm install
```

Sign in with Rayfin if required:

```bash
npx rayfin login
```

Start the local development environment:

```bash
npm run dev
```

Build the frontend for production:

```bash
npm run build
```

Deploy the application to the configured Fabric environment:

```bash
npx rayfin up
```

> Local environment files and deployment state are intentionally excluded from source control. Configure your own environment and Fabric connection details; do not commit `.env`, `.env.local`, connection strings, access tokens, or other secrets.

## Notes

- The source dataset is not included in this repository. Obtain it from its original source and configure the Snowflake loading paths for your environment.
- The `.pbix` report is included as a project artifact. You may need to update its Snowflake connection, credentials, or semantic model settings when opening it in another environment.
- The deployed Fabric App depends on the configured Fabric workspace, semantic model, permissions, and Rayfin connector. The deployment URL is provided for demonstration; access may require authentication.
- The repository contains the application source and SQL scripts, not a copy of the Snowflake-hosted data.

## License

See [LICENSE](LICENSE) for the repository license.
