# Data Cleaning Log & Quality Assessment Report

**Project**: Syntecxhub Banking Risk Analytics  
**Date**: 2026-06-11  
**Analyst**: Priya Pradeep Nakate  
**Role**: Senior Data Analyst & SQL Analyst  

---

## 1. Initial Data Audit Findings
Before executing any ETL pipeline, a comprehensive data audit was performed using Python. Below is the summary of issues identified:

| Table Name | Column | Issue Identified | Records Impacted | Severity | Rationale for Fix |
|---|---|---|---|---|---|
| `BORROWER_DIMENSION` | `EMP_TITLE` | Missing (Null) values | 1,438 (3.73%) | Medium | Standardize missing job titles to prevent empty visual filters in Power BI and keep reporting neat. |
| `LOANS_DIMENSION` | `TERM` | Trailing/leading whitespaces (e.g., `" 36 months"`) | All (100%) | Low | Spaces cause issues with text matching in SQL and lead to visual alignment glitches in reports. |
| `Date_Dimension_tab` | `DAYOFWEEK` | Trailing spaces (e.g., `"Saturday "`) | All (100%) | Low | Break relational joins or string matches if not cleaned. |
| `Date_Dimension_tab` | `MONTHNAME` | Trailing spaces (e.g., `"October  "`) | All (100%) | Low | Causes display sorting and grouping issues in dashboards. |
| `Date_Dimension_tab` | `ISWEEKEND` | Trailing spaces | All (100%) | Low | Standardizes Boolean filter flag. |

---

## 2. Programmatic Cleaning Steps (ETL Pipeline)
An automated ETL pipeline (`clean_and_normalize.py`) was developed to perform the following treatments:

### Step 2.1: Text Standardization (Trim Operations)
Applied a trim (`strip()`) function to all string columns across all tables.
- **Before**: `" 36 months"`, `"Saturday "`, `"October  "`
- **After**: `"36 months"`, `"Saturday"`, `"October"`

### Step 2.2: Missing Value Imputation
- Identified that `EMP_TITLE` had 1,438 missing values.
- **Treatment**: Replaced `NaN` values with the string `"Unknown"` to maintain data integrity and allow recruiters or users to filter by "Unknown" employment titles.
- Replaced missing `EMP_LENGTH` values with `"Unknown"`.

### Step 2.3: Data Type Enforcement & Field Standardization
- Enforced lowercase column headers across all tables to standardize schema naming conventions.
- Standardized all date keys (e.g., `11-NOV-2021` in `LOANS_FACT` and `30-OCT-2021` in `Date_Dimension_tab`) to ensure exact case-sensitive string matching for direct referential integrity.

---

## 3. Data Normalization & Schema Transformation
To evolve the dataset into an industry-standard Star Schema, the original files were refactored into normalized entities:

### 3.1 Splitting the Borrower Dimension
- **Source**: `BORROWER_DIMENSION.csv` (contained both personal finance data and job data).
- **Target**:
  - `dim_customer.csv`: Contains `borrower_id`, `annual_income`, `home_ownership`, and a new calculated column `income_category` (`Low` <$50k, `Medium` $50k-$100k, `High` >$100k).
  - `dim_employment.csv`: Contains `borrower_id`, `emp_title`, and `emp_length`.
- **Relationship**: 1-to-1 relationship on `borrower_id`.

### 3.2 Normalizing Grade and Purpose
- **Source**: `LOANS_DIMENSION.csv` (flat table containing terms, grade, subgrade, status, purpose, and verification status).
- **Target**:
  - `dim_loan_purpose.csv`: Normalized unique loan purposes, mapping them to structured surrogate keys (`P01` to `P14`).
  - `dim_loan_grade.csv`: Normalized credit grades/subgrades, mapping them to structured surrogate keys (`G01` to `G35`).
  - `dim_loan_details.csv`: Stores `dim_loan_id`, `term`, `loan_status`, `verification_status`, `purpose_id`, and `grade_id`.
- **Relationship**: Eases query performance and represents professional normalized design.

### 3.3 Geographic Enrichment
- **Source**: `GEOGRAPHIC_DIMENSION.csv` (only contained state codes).
- **Target**: `dim_geography.csv` (state codes mapped to full `state_name` and macro `region`: Northeast, Midwest, South, West).
- **Enrichment Mapping**:
  - Mapped two-letter codes (e.g., `KY`) to full names (e.g., `Kentucky`) and regions (e.g., `South`) to support regional heat maps and geographic roll-up analyses.

---

## 4. Post-ETL Verification
Following the execution of the pipeline, a schema verification script (`verify_integrity.py`) checked 100% of the output:
- **Referential Integrity**: 0 unmatched keys across all dimensions. All foreign keys in `fact_loan` resolved perfectly.
- **Outlier Bounds**: Loan amounts range from $500 to $35,000; DTI ranges from 0.0% to 29.99%; interest rates range from 5.42% to 24.59%. No null values or negative amounts exist in the clean datasets.
