# Technical Documentation: Star Schema & Data Analytics Pipeline

This document provides the developer and database administrator reference for the data warehousing, ETL pipeline, and analytical queries implemented in the **Banking Risk Analytics Platform**.

---

## 1. Database Warehousing & Schema Design

To optimize query execution speed, eliminate redundancy, and support complex reports, raw transactional lending records are restructured into a **Star Schema** centered on a transaction fact table joined to six conformed dimensions.

```text
                  dim_customer [1] ────┐
                                       │
                dim_employment [1] ────┼─── fact_loan [Fact] ───[M] dim_geography [1]
                                       │
  dim_loan_details         [M] ────┘
         │                             │
         ├── dim_loan_grade            └─── dim_date [1] (Role-Playing)
         └── dim_loan_purpose
```

### 1.1 Fact Table: `fact_loan`
Stores core numeric metrics of the lending portfolio and conformed keys linking to dimensions.
* **Primary Key**: `fact_loan_id` (Integer)
* **Foreign Keys**:
  * `borrower_id` ──> `dim_customer[borrower_id]`
  * `dim_loan_id` ──> `dim_loan_details[dim_loan_id]`
  * `state_code` ──> `dim_geography[state_code]`
  * `issue_date_id` ──> `dim_date[datekey]` (Active)
  * `last_payment_date_id` ──> `dim_date[datekey]` (Inactive)
  * `next_payment_date_id` ──> `dim_date[datekey]` (Inactive)
  * `last_credit_pull_date_id` ──> `dim_date[datekey]` (Inactive)
* **Numeric Columns**: `loan_amount`, `int_rate`, `installment`, `total_payment`, `dti`.
* **Casing Standards**: `application_type` (standardized text: `INDIVIDUAL`, `JOINT`).

### 1.2 Dimension Tables
1. **`dim_customer`**: Stores borrower demographics (`borrower_id` PK, `annual_income`, `home_ownership`, and derived `income_category` [`Low`, `Medium`, `High`]).
2. **`dim_employment`**: Stores borrower career profiles (`borrower_id` PK, job `emp_title`, and tenure `emp_length` [imputed to `"Unknown"` if missing]).
3. **`dim_loan_details`**: Stores contractual parameters (`dim_loan_id` PK, `term` [`36 months`, `60 months`], `loan_status` [`Fully Paid`, `Current`, `Charged Off`], `verification_status`, and mappings `purpose_id` FK and `grade_id` FK).
4. **`dim_loan_purpose`**: Mappings for borrower intent (`purpose_id` PK from `P01` to `P14`, and descriptive `purpose`).
5. **`dim_loan_grade`**: Mappings for underwriting risk grades (`grade_id` PK from `G01` to `G35`, macro-grade `grade` [A-G], and micro-grade `sub_grade` [A1-G5]).
6. **`dim_geography`**: Spatial reporting attributes (`state_code` PK, full `state_name`, and derived macro-region `region` [`Northeast`, `Midwest`, `South`, `West`]).
7. **`dim_date`**: Calendar date dimension supporting time intelligence (`datekey` PK [e.g., `11-NOV-2021`], `day`, `month`, `year`, `quarter`, `dayofweek`, `monthname`, and weekend flag `isweekend`).

---

## 2. Python ETL Data Pipeline (`scripts/`)

The ETL pipeline consists of two scripts written in Python (`pandas`, `numpy`) located under `scripts/`.

### 2.1 Transformation Pipeline (`scripts/clean_and_normalize.py`)
- **Data Standardization**: Trims leading/trailing whitespace, forces header names to lowercase, standardizes strings.
- **Null Imputation**: Automatically maps missing employer title (`emp_title`) and employment length (`emp_length`) values to `"Unknown"`.
- **Borrower Income Categorization**:
  $$Income\ Category = \begin{cases} Low & \text{if } Income < \$50,000 \\ Medium & \text{if } \$50,000 \le Income \le \$100,000 \\ High & \text{if } Income > \$100,000 \end{cases}$$
- **Geographic Regional Mapping**: Maps the two-letter state abbreviations (`state_code`) to macro-regions: `Northeast` (e.g. NY, NJ, PA), `Midwest` (e.g. IL, OH, MI), `South` (e.g. TX, FL, GA), and `West` (e.g. CA, AZ, OR).
- **Dimensional Splitting**: Separates the flat dataset into primary key/foreign key aligned CSV tables under `data/processed/`.

### 2.2 Post-ETL Verification (`scripts/verify_integrity.py`)
Executes automated tests to verify:
1. **Primary Key Uniqueness**: Tests that every PK in our dimension and fact tables is unique.
2. **Referential Integrity**: Verifies that every foreign key in `fact_loan` and `dim_loan_details` exists in the linked dimension PK.
3. **Role-Playing Date Relations**: Checks that all inactive join keys (`last_payment_date_id`, `next_payment_date_id`, `last_credit_pull_date_id`) join successfully to `dim_date` (except null values representing missing entries).
4. **Value Constraints**: Ensures interest rates, loan amounts, and DTI ratios fall within expected numerical ranges.

---

## 3. SQL Relational Query Catalogue (`sql/`)

Below are the SQL scripts written to setup, aggregate, and analyze the data model.

### 3.1 Table Definition & Ingestion (`sql/01_database_setup.sql`)
```sql
-- Create Conformed Dimension Tables
CREATE TABLE dim_date (
    datekey VARCHAR(20) PRIMARY KEY,
    day INT,
    month INT,
    year INT,
    quarter INT,
    dayofweek VARCHAR(15),
    monthname VARCHAR(15),
    isweekend CHAR(1)
);

CREATE TABLE dim_geography (
    state_code VARCHAR(2) PRIMARY KEY,
    state_name VARCHAR(50),
    region VARCHAR(15)
);

CREATE TABLE dim_customer (
    borrower_id INT PRIMARY KEY,
    annual_income DECIMAL(15,2),
    home_ownership VARCHAR(20),
    income_category VARCHAR(10)
);

CREATE TABLE dim_employment (
    borrower_id INT PRIMARY KEY,
    emp_length VARCHAR(20),
    emp_title VARCHAR(100)
);

CREATE TABLE dim_loan_purpose (
    purpose_id VARCHAR(5) PRIMARY KEY,
    purpose VARCHAR(50)
);

CREATE TABLE dim_loan_grade (
    grade_id VARCHAR(5) PRIMARY KEY,
    grade VARCHAR(2),
    sub_grade VARCHAR(5)
);

CREATE TABLE dim_loan_details (
    dim_loan_id INT PRIMARY KEY,
    term VARCHAR(20),
    loan_status VARCHAR(20),
    verification_status VARCHAR(20),
    purpose_id VARCHAR(5) REFERENCES dim_loan_purpose(purpose_id),
    grade_id VARCHAR(5) REFERENCES dim_loan_grade(grade_id)
);

-- Create Transaction Fact Table
CREATE TABLE fact_loan (
    fact_loan_id INT PRIMARY KEY,
    borrower_id INT REFERENCES dim_customer(borrower_id),
    dim_loan_id INT REFERENCES dim_loan_details(dim_loan_id),
    state_code VARCHAR(2) REFERENCES dim_geography(state_code),
    issue_date_id VARCHAR(20) REFERENCES dim_date(datekey),
    last_payment_date_id VARCHAR(20),
    next_payment_date_id VARCHAR(20),
    last_credit_pull_date_id VARCHAR(20),
    loan_amount DECIMAL(12,2),
    int_rate DECIMAL(6,4),
    installment DECIMAL(10,2),
    total_payment DECIMAL(12,2),
    dti DECIMAL(5,4),
    application_type VARCHAR(15)
);
```

### 3.2 Volume & Collection Summary (`sql/02_portfolio_analysis.sql`)
```sql
SELECT 
    COUNT(fact_loan_id) AS total_loans,
    SUM(loan_amount) AS total_funded_amount,
    SUM(total_payment) AS total_amount_received,
    ROUND(AVG(int_rate) * 100, 2) AS avg_int_rate,
    ROUND(
        (SUM(total_payment) - SUM(loan_amount)) / SUM(loan_amount) * 100, 
        2
    ) AS net_cash_yield_pct
FROM fact_loan;
```

### 3.3 Credit Grade Risk & Pricing Analysis (`sql/04_risk_and_default_analysis.sql`)
```sql
SELECT 
    dlg.grade,
    COUNT(fl.fact_loan_id) AS total_loans,
    SUM(fl.loan_amount) AS total_funded,
    ROUND(AVG(fl.int_rate) * 100, 2) AS avg_int_rate_pct,
    ROUND(
        COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(*), 
        2
    ) AS default_rate_pct,
    ROUND(
        (SUM(fl.total_payment) / SUM(fl.loan_amount)) * 100, 
        2
    ) AS net_repayment_ratio_pct
FROM fact_loan fl
JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id
JOIN dim_loan_grade dlg ON dld.grade_id = dlg.grade_id
GROUP BY dlg.grade
ORDER BY dlg.grade;
```

### 3.4 Month-over-Month Growth Trend (`sql/06_monthly_trends.sql`)
```sql
WITH monthly_metrics AS (
    SELECT 
        d.year,
        d.month,
        d.monthname,
        COUNT(fl.fact_loan_id) AS current_month_apps,
        SUM(fl.loan_amount) AS current_month_funded
    FROM fact_loan fl
    JOIN dim_date d ON fl.issue_date_id = d.datekey
    GROUP BY d.year, d.month, d.monthname
)
SELECT 
    year,
    monthname,
    current_month_apps,
    LAG(current_month_apps) OVER (ORDER BY year, month) AS prev_month_apps,
    ROUND(
        (current_month_apps - LAG(current_month_apps) OVER (ORDER BY year, month)) * 100.0 / 
        LAG(current_month_apps) OVER (ORDER BY year, month), 
        2
    ) AS mom_apps_growth_pct,
    current_month_funded,
    LAG(current_month_funded) OVER (ORDER BY year, month) AS prev_month_funded,
    ROUND(
        (current_month_funded - LAG(current_month_funded) OVER (ORDER BY year, month)) * 100.0 / 
        LAG(current_month_funded) OVER (ORDER BY year, month), 
        2
    ) AS mom_funded_growth_pct
FROM monthly_metrics
ORDER BY year, month;
```
