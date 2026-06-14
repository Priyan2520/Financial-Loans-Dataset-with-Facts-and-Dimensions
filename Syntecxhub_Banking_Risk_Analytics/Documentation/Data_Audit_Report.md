# Data Audit & Quality Assessment Report

**Project Name**: Syntecxhub Banking Risk Analytics  
**Project Owner**: Priya Pradeep Nakate  
**Organization**: Syntecxhub  
**Hiring Manager Review Date**: 2026-06-11  
**Analyst**: Senior Data Analyst  

---

## 1. Executive Summary & Audit Methodology
This audit profiles the raw datasets to establish a baseline of data health prior to data warehouse ingestion. We analyzed six database files to evaluate schema alignment, missing value frequencies, duplicate counts, value distributions, and key constraint referential integrity.

The overall database is in **excellent health**, with 100% referential integrity between the Fact and Dimension keys. However, minor data quality anomalies (trailing whitespaces and missing text fields) were detected and resolved during the ETL stage.

---

## 2. Dataset Overview

### A. Record & Dimension Summary
The data warehouse contains one fact table and five raw dimension tables:

| Source File Name | Logical Entity | Row Count | Column Count | Primary Key | Foreign Keys |
|---|---|---|---|---|---|
| `LOANS_FACT.csv` | Loan Facts | 38,576 | 14 | `FACT_LOAN_ID` | `BORROWER_ID`, `DIM_LOAN_ID`, `STATE_CODE`, `ISSUE_DATE_ID`, `LAST_PAYMENT_DATE_ID`, `NEXT_PAYMENT_DATE_ID`, `LAST_CREDIT_PULL_DATE_ID` |
| `BORROWER_DIMENSION.csv` | Borrower Dimension | 38,576 | 5 | `BORROWER_ID` | None |
| `LOANS_DIMENSION.csv` | Loan Details Dimension | 3,416 | 7 | `DIM_LOAN_ID` | None |
| `GEOGRAPHIC_DIMENSION.csv` | Geographic Dimension | 50 | 1 | `STATE_CODE` | None |
| `DATE_DIMENSION.csv` | Date List Dimension | 396 | 1 | `DATE_ID` | None |
| `Date_Dimension_tab.csv` | Full Calendar Dimension | 1,126 | 8 | `DATEKEY` | None |

---

## 3. Data Schema & Types

### 3.1 Table: `LOANS_FACT`
Stores transaction facts for each loan disbursement and repayment.
- `FACT_LOAN_ID` (int64) - PK
- `LOAN_AMOUNT` (int64) - Principal loan value
- `INT_RATE` (float64) - Annual interest rate (decimal format)
- `INSTALLMENT` (float64) - Monthly payment amount
- `TOTAL_PAYMENT` (int64) - Cumulative payments collected
- `DTI` (float64) - Debt-to-Income ratio
- `APPLICATION_TYPE` (object) - Individual vs. joint application
- `DIM_LOAN_ID` (int64) - FK to Loan Dimension
- `BORROWER_ID` (int64) - FK to Borrower Dimension
- `STATE_CODE` (object) - FK to Geography Dimension
- `ISSUE_DATE_ID` (object) - FK to Date Dimension (Active)
- `LAST_PAYMENT_DATE_ID` (object) - FK to Date Dimension
- `NEXT_PAYMENT_DATE_ID` (object) - FK to Date Dimension
- `LAST_CREDIT_PULL_DATE_ID` (object) - FK to Date Dimension

### 3.2 Table: `BORROWER_DIMENSION`
Contains borrower demographics and financial strength attributes.
- `BORROWER_ID` (int64) - PK
- `EMP_LENGTH` (object) - Length of employment in years
- `EMP_TITLE` (object) - Borrower job title
- `HOME_OWNERSHIP` (object) - Housing status (Mortgage, Rent, Own, etc.)
- `ANNUAL_INCOME` (int64) - Annual gross income

### 3.3 Table: `LOANS_DIMENSION`
Contains metadata regarding the loan contracts.
- `DIM_LOAN_ID` (int64) - PK
- `GRADE` (object) - Underwriting credit grade (A to G)
- `SUB_GRADE` (object) - Credit sub-grade (A1 to G5)
- `TERM` (object) - Loan repayment duration (36 or 60 months)
- `LOAN_STATUS` (object) - Loan state (Fully Paid, Charged Off, Current)
- `PURPOSE` (object) - Loan categorization (e.g. Debt consolidation, Credit card)
- `VERIFICATION_STATUS` (object) - Income verification status

### 3.4 Table: `Date_Dimension_tab`
Conformed calendar dimension for time intelligence reporting.
- `DATEKEY` (object) - PK
- `DAY` (int64) - Calendar day of month
- `MONTH` (int64) - Month number (1-12)
- `YEAR` (int64) - Calendar year
- `QUARTER` (int64) - Fiscal quarter (1-4)
- `DAYOFWEEK` (object) - Day name (e.g. Monday)
- `MONTHNAME` (object) - Month name (e.g. October)
- `ISWEEKEND` (object) - Flag (Y/N)

---

## 4. Data Quality & Profiling Report

### 4.1 Missing Values & Imputations
Only one column across the entire dataset contains missing values:

| Table | Column | Null Count | Null % | Risk / Impact | Recommended Treatment |
|---|---|---|---|---|---|
| `BORROWER_DIMENSION` | `EMP_TITLE` | 1,438 | 3.73% | Visual filters in dashboards will show blank values, which looks unprofessional. | Fill NULLs with the string `"Unknown"` and trim whitespaces. |

All other tables and columns are 100% populated.

### 4.2 Duplicate Records
Deduplication checks were run on all tables:
- `LOANS_FACT`: 0 duplicates
- `BORROWER_DIMENSION`: 0 duplicates
- `LOANS_DIMENSION`: 0 duplicates
- `GEOGRAPHIC_DIMENSION`: 0 duplicates
- `Date_Dimension_tab`: 0 duplicates
*Conclusion*: No duplicate transaction rows exist. Row granularity is correct.

### 4.3 Data Consistency Issues (Trailing Whitespace)
- **Problem**: Multiple text dimensions had leading/trailing spaces.
  - In `LOANS_DIMENSION[TERM]`, values were stored with leading spaces: `" 36 months"` and `" 60 months"`.
  - In `Date_Dimension_tab[DAYOFWEEK]` and `[MONTHNAME]`, values had trailing spaces (e.g., `"Saturday "`, `"October  "`).
- **Impact**: String matches in SQL joins and slicers would fail if not exact.
- **Treatment**: Programmatically trim all string fields in the ETL process.

### 4.4 Numeric Outlier Analysis
A standard Boxplot Outlier check (using IQR = $Q_3 - Q_1$) was performed on the numeric facts:

- **`LOAN_AMOUNT`** (Range: $500 to $35,000 | Mean: $11,296 | StdDev: $7,461)
  - Outliers (> $32,000): 1,208 records (3.13%).
  - *Interpretation*: These represent large-size loans approved for high-net-worth borrowers. They are valid transactions, not errors.
- **`INT_RATE`** (Range: 5.42% to 24.59% | Mean: 12.05% | StdDev: 3.72%)
  - Outliers (> 23%): 78 records (0.20%).
  - *Interpretation*: High-risk subprime originations. Valid.
- **`DTI`** (Range: 0.00% to 29.99% | Mean: 13.33% | StdDev: 6.67%)
  - Outliers: 0 records (0.00%).
  - *Interpretation*: The DTI has a hard cap at 30% in this dataset, indicating strict debt limit underwriting.

---

## 5. Referential Integrity Validation
To ensure table connections behave properly, cross-table key validations were performed:

1. **Borrower ID Validation**:
   - `fact_loan.borrower_id` mapped against `borrower_dimension.borrower_id`.
   - **Result**: **0 orphan records**. 100% of fact keys match dimension keys.
2. **Loan ID Validation**:
   - `fact_loan.dim_loan_id` mapped against `loans_dimension.dim_loan_id`.
   - **Result**: **0 orphan records**. 100% match.
3. **Geography Validation**:
   - `fact_loan.state_code` mapped against `geographic_dimension.state_code`.
   - **Result**: **0 orphan records**. 100% match.
4. **Date Validation**:
   - All four date keys in `fact_loan` (`issue_date_id`, `last_payment_date_id`, `next_payment_date_id`, `last_credit_pull_date_id`) were mapped against `Date_Dimension_tab.DATEKEY`.
   - **Result**: **0 orphan records**. 100% of dates resolve.
