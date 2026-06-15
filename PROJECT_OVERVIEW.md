# Project Overview: Banking Risk Analytics & Loan Portfolio Intelligence

This document provides a comprehensive overview of the **Banking Risk Analytics & Loan Portfolio Intelligence Platform** developed by **Priya Pradeep Nakate** during her Data Analytics Internship at **SyntecxHub** (15 May 2025 – 15 June 2025).

---

## 1. Executive Context & Business Problem

Lending institutions generate significant revenue from interest fees, but they are exposed to **credit risk**—the financial loss resulting from a borrower's failure to repay a loan. Managing this risk requires balancing portfolio growth with underwriting quality. 

This project analyzes a retail lending portfolio of **38,576 loans** representing **$435.76 million** in total disbursements. While the overall portfolio is profitable, returning **$473.07 million** in collections (an overall yield of **8.56%**), it carries a **13.82% default rate** (5,333 charged-off loans). 

### The Challenge
The raw lending data was stored in flat, unnormalized transactional tables with missing fields, duplicate entries, and inconsistent casing. To profile credit quality, track default rates, and optimize interest rate pricing, the data needed to be transformed into a structured, high-performance reporting system.

---

## 2. Project Objectives

1. **Data Normalization & Warehousing**: Establish an enterprise-grade database model (Star Schema) to optimize reporting speed, enforce referential integrity, and reduce redundant records.
2. **ETL Automation**: Build a Python data pipeline to ingest raw transaction files, clean missing inputs, group variables logically, and export clean datasets.
3. **Credit Risk Segmentation**: Identify credit defaults across terms, borrower annual income brackets, employment tenures, debt-to-income (DTI) ratios, and geographic locations.
4. **Pricing Yield Analysis**: Determine if interest rates charged on high-risk loans are sufficient to cover default losses.
5. **Business Intelligence Reporting**: Construct a conformed 5-page interactive dashboard in Power BI displaying KPIs, trends, and risk concentrations.

---

## 3. Data Architecture & Pipeline

The system uses a layered architecture, starting from raw CSV flat files, running through a Python cleaning script, normalizing into a conformed Star Schema, and loading into SQL queries and Power BI visuals.

```text
  [Raw Transaction CSVs]
             │
             ▼ (scripts/clean_and_normalize.py)
   [Normalized Data Warehouse (Star Schema)]
     ├── fact_loan (Transaction measures)
     ├── dim_customer (Income tiers, home ownership)
     ├── dim_employment (Tenures and job titles)
     ├── dim_loan_details (Status, grades, purposes)
     ├── dim_geography (State details, regions)
     └── dim_date (Calendar dates, quarters)
             │
             ├──────────────────────────┐
             ▼                          ▼
   [SQL Analytics Scripts]      [Power BI Dashboards]
   (sql/01_to_06_queries)       (dashboard/Banking_Risk_Analytics.pbix)
             │                          │
             └────────────┬─────────────┘
                          ▼
            [Credit Risk Committee Action]
```

### 3.1 Python ETL Pipeline (`scripts/`)
- **Standardization**: Trims leading/trailing whitespace, standardizes column headers to lowercase, and formats dates.
- **Imputation**: Identifies null employment titles and tenure lengths, replacing them with `"Unknown"`.
- **Feature Engineering**: Derives the borrower `income_category` (`Low` < $50k, `Medium` $50k-$100k, `High` > $100k) and maps state abbreviations to geographic regions (`Northeast`, `Midwest`, `South`, `West`).
- **Integrity Testing**: `scripts/verify_integrity.py` runs automated unit tests post-ETL to ensure primary keys are unique and foreign key joins match 100% (both active and inactive joins).

### 3.2 SQL Relational Analytics (`sql/`)
Contains relational queries designed for credit analysis:
- **`01_database_setup.sql`**: Script to define table schemas, create primary/foreign keys, and copy processed CSV data.
- **`02_portfolio_analysis.sql`**: General queries to compute total applications, funded amounts, and default percentages.
- **`03_customer_segmentation.sql`**: Analysis of defaults across income brackets, housing, and job tenures.
- **`04_risk_and_default_analysis.sql`**: Queries isolating term performance (36-month vs 60-month) and debt-to-income default distributions.
- **`05_geographic_analysis.sql`**: Regional volume and default summaries.
- **`06_monthly_trends.sql`**: Month-over-Month originations growth using SQL window functions (`LAG()`).

### 3.3 Power BI & DAX Reporting (`dashboard/`)
Built an interactive 5-page report featuring:
- **Page 1: Executive Overview**: High-level originations, repayments, and active exposure.
- **Page 2: Portfolio Analysis**: Deep-dive into terms, credit grades, and income brackets.
- **Page 3: Borrower Risk Profile**: Correlating job tenure, housing status, and defaults.
- **Page 4: KPI & Growth**: Time-intelligence analysis comparing Month-over-Month volume trends.
- **Page 5: Geographic Risk**: Regional heat maps mapping state concentrations of default risk.

---

## 4. Key Business Insights

1. **Underpriced Long-Term Loans**: 60-month terms default at **22.34%** (more than double the 36-month rate of **10.71%**). However, their average interest rate (**14.83%**) is only 3.8% higher than 36-month loans (**11.03%**). This pricing does not cover the credit risk.
2. **Grade G Deficit**: Grade G loans carry a **31.31% default rate** but are charged an average interest rate of only **21.40%**, resulting in a net loss segment for the bank.
3. **Small Business Lending Volatility**: Small business loans have a **25.62% default rate** ($24.12M funded), reflecting the inherent cash-flow risks of early-stage businesses.
4. **DTI Tipping Point**: Portfolio defaults jump by **176 basis points** when a borrower's DTI ratio crosses **10%**, signaling a clear credit risk boundary.
5. **Geographic Risk Concentrations**: The West region carries the highest default rate (**15.12%**), whereas the Northeast region represents our most stable, lowest-risk territory (**12.71%** default rate).

---

## 5. Strategic Recommendations

- **60-Month Underwriting Caps**: Increase base interest rates on 60-month terms by **250 basis points** and restrict them to borrowers in Grade A or B.
- **Revise Grade G Rates**: Elevate interest rates on Grades F and G by **300 basis points** to offset default losses.
- **Collateral Mandates**: Enforce collateral requirements or personal guarantees for small business loans exceeding $10,000.
- **Borrower leverage Caps**: Limit maximum DTI to **20%** for applicants who rent.
- **Geographic Expansion**: Shift origination marketing focus toward Northeast states (NY, NJ, PA) to capture low-risk, stable returns.
