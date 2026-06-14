# Solution Architecture

This document outlines the technical architecture and data flow for the Banking Risk Analytics and Loan Portfolio Intelligence solution.

---

## 1. End-to-End Data Flow

The diagram below maps how raw transactional data is ingested, structured, queried, and turned into strategic business decisions:

```mermaid
flowchart TD
    %% Data Ingestion Stage
    subgraph Ingestion ["1. Data Ingestion"]
        Raw["Raw CSV Files (Dataset/raw/)"]
    end

    %% Data Engineering Stage
    subgraph Engineering ["2. Data Engineering & ETL"]
        Clean["Data Cleaning (clean_and_normalize.py)"]
        Validate["Data Validation (verify_integrity.py)"]
    end

    %% Data Warehousing Stage
    subgraph Warehousing ["3. Data Warehousing (Star Schema)"]
        Dims["Dimension Tables (dim_customer, dim_employment, dim_geography, dim_date, dim_loan_details, dim_loan_purpose, dim_loan_grade)"]
        Fact["Fact Table (fact_loan)"]
    end

    %% Analysis Stage
    subgraph Analysis ["4. Analysis & BI Model"]
        SQL["SQL Analytics (SQL/ folder)"]
        PBI["Power BI Data Model & DAX Formulas"]
    end

    %% Presentation Stage
    subgraph Presentation ["5. Reporting & Decision Support"]
        Dash["Executive Dashboards (5 Pages)"]
        Insights["Business Insights (Insights_Report.md)"]
        Action["Strategic Recommendations (Business_Recommendations.md)"]
    end

    %% Connectors
    Raw --> Clean
    Clean --> Dims
    Clean --> Fact
    Dims & Fact --> Validate
    Validate --> SQL
    Validate --> PBI
    SQL --> Insights
    PBI --> Dash
    Dash --> Insights
    Insights --> Action
```

---

## 2. Component Descriptions

### 2.1 Ingestion & Processing
* **Raw Loan Data**: Original transactional and borrower records from the loan book.
* **Data Cleaning (`clean_and_normalize.py`)**: Uses Python and `pandas` to format text, replace missing values with `"Unknown"`, calculate income groups, and map regional groupings.
* **Data Validation (`verify_integrity.py`)**: Automated script that tests key constraints (primary key uniqueness, foreign key joins) and checks for data outliers before load.

### 2.2 Data Warehousing
* **Dimension Tables**: Lookup tables containing descriptive attributes (customer profiles, employment records, geography details, calendars, and credit grades).
* **Fact Table (`fact_loan`)**: Holds foreign keys to the dimensions and the numerical metrics (loan amount, interest rate, installment, total payments, and DTI ratios).

### 2.3 Analytics & Reporting
* **SQL Analytics**: Scripts containing analytical queries (window functions, CTEs) to check growth and default rates.
* **Power BI Data Model**: Connects the processed tables using a Star Schema layout. Inactive joins handle multiple dates (last payment, next payment, credit pull) using DAX `USERELATIONSHIP`.
* **Executive Dashboards**: Five interactive report pages (Executive Overview, Loan Portfolio Analysis, Borrower Risk Analysis, KPI Dashboard, and Risk Segmentation Dashboard) to help risk officers drill down into trends.
* **Business Insights & Recommendations**: Actionable reports that translate portfolio metrics into changes in credit limits and interest rate pricing.
