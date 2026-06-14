# Data Preparation & ETL Pipeline Guide

This guide describes how the raw lending data is processed, cleaned, and restructured into a clean Star Schema data model ready for analysis.

## Overview
The raw data comes in flat CSV files with mixed casing, leading/trailing whitespaces, missing job details, and unmapped state codes. To make this data useful for analytical queries and BI reports, we built a Python ETL process that performs two major steps:
1. **Cleaning and Normalization** (`clean_and_normalize.py`)
2. **Quality and Referential Integrity Verification** (`verify_integrity.py`)

Both scripts are located in the `Scripts/` folder.

---

## 1. The Processing Workflow

The data preparation steps are automated using Python and `pandas`:

```mermaid
flowchart TD
    RawData["Raw CSVs (Dataset/raw/)"] --> Clean["Standardize Text & Case (strip, lower)"]
    Clean --> SplitBorrower["Split Borrower Data"]
    Clean --> MapGeo["Map State Codes to Regions"]
    Clean --> NormLoan["Normalize Grades & Purposes"]
    
    SplitBorrower --> DimCust["dim_customer.csv"]
    SplitBorrower --> DimEmp["dim_employment.csv"]
    MapGeo --> DimGeo["dim_geography.csv"]
    NormLoan --> DimPurpose["dim_loan_purpose.csv"]
    NormLoan --> DimGrade["dim_loan_grade.csv"]
    NormLoan --> DimDetails["dim_loan_details.csv"]
    Clean --> FactLoan["fact_loan.csv"]
    
    DimCust & DimEmp & DimGeo & DimPurpose & DimGrade & DimDetails & FactLoan --> Verify["verify_integrity.py"]
    Verify --> Out["Processed CSVs (Dataset/processed/)"]
```

### Data Cleaning and Normalization Steps:
* **Standardizing Text**: We trimmed leading and trailing whitespaces from all text columns (such as `" 36 months"` or `"Saturday "`) and converted all column headers to lowercase.
* **Imputing Missing Values**: We mapped missing employment titles and employment lengths to `"Unknown"` to avoid empty filters in the dashboard and keep queries clean.
* **Splitting Customer Profiles**: We split the flat `BORROWER_DIMENSION.csv` into:
  * `dim_customer`: Contains income, home ownership, and a derived column called `income_category` (`Low` <$50k, `Medium` $50k-$100k, `High` >$100k).
  * `dim_employment`: Contains employment details (length, job title).
* **Enriching Geography**: The raw geography table only contains state codes (e.g. `KY`). We mapped these to full state names (`Kentucky`) and macro-regions (`South`, `West`, `Midwest`, `Northeast`) using an internal mapping dictionary.
* **Normalizing Loan Attributes**: We split the flat `LOANS_DIMENSION.csv` into lookup tables to avoid repeating long text labels and optimize data storage:
  * `dim_loan_purpose`: Standardized unique purposes with surrogate keys (`P01` to `P14`).
  * `dim_loan_grade`: Standardized unique grade combinations with surrogate keys (`G01` to `G35`).
  * `dim_loan_details`: Holds the remaining attributes (`term`, `status`, `verification`) and references the grade and purpose surrogate keys.

---

## 2. Data Validation & Quality Checks

After processing, we run a validation script (`verify_integrity.py`) to test the files before loading them into a database or Power BI. It performs the following checks:

* **Primary Key Uniqueness**: Confirms that primary keys in all dimension tables and the fact table have no duplicates.
* **Referential Integrity**: Verifies that every foreign key in the fact table (`fact_loan`) exists in its corresponding dimension table (e.g. `borrower_id`, `state_code`, `dim_loan_id`, `datekey`).
* **Inactive Relationship Support**: Confirms referential integrity for fields used in inactive joins (e.g. `last_payment_date_id`, `next_payment_date_id`, and `last_credit_pull_date_id` mapped to the date dimension).
* **Value Range Audits**: Checks numerical values for realistic ranges:
  * Interest rates must be positive and under 50%.
  * Debt-to-income (DTI) ratios must be within 0% to 100%.
  * Loan amounts must be positive.

---

## 3. How to Run the Scripts

Make sure you have `pandas` installed:
```bash
pip install pandas
```

To run the data cleaning pipeline:
```bash
python Syntecxhub_Banking_Risk_Analytics/Scripts/clean_and_normalize.py
```

To verify the processed data:
```bash
python Syntecxhub_Banking_Risk_Analytics/Scripts/verify_integrity.py
```
