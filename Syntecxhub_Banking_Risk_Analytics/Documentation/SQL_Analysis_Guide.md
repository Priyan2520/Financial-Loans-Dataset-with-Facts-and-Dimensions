# SQL Analysis Guide

This guide details the SQL analytical scripts used to query the loan portfolio database. These queries are designed to run on a relational database (PostgreSQL, MySQL, or SQL Server) after loading the processed Star Schema tables.

The SQL scripts are organized in the `SQL/` directory of this repository:
1. `01_database_setup.sql`: Table creation, primary keys, foreign keys, and indexes.
2. `02_portfolio_analysis.sql`: Broad KPIs for the entire loan portfolio.
3. `03_customer_segmentation.sql`: Borrower characteristics, income groups, and housing.
4. `04_risk_and_default_analysis.sql`: Underwriting thresholds, grade pricing, and default rates.
5. `05_geographic_analysis.sql`: State and regional concentrations.
6. `06_monthly_trends.sql`: Monthly originations velocity and growth trends.

---

## 1. Database Setup & Schema Creation
The setup script defines the tables, data types, and primary/foreign key relationships to recreate the Star Schema in SQL.

```sql
-- Create Grade dimension table
CREATE TABLE dim_loan_grade (
    grade_id VARCHAR(10) PRIMARY KEY,
    grade VARCHAR(2),
    sub_grade VARCHAR(5)
);

-- Create Purpose dimension table
CREATE TABLE dim_loan_purpose (
    purpose_id VARCHAR(10) PRIMARY KEY,
    purpose VARCHAR(50)
);

-- Create Customer dimension table
CREATE TABLE dim_customer (
    borrower_id INT PRIMARY KEY,
    annual_income NUMERIC(15, 2),
    home_ownership VARCHAR(20),
    income_category VARCHAR(20)
);

-- Create Employment dimension table
CREATE TABLE dim_employment (
    borrower_id INT PRIMARY KEY REFERENCES dim_customer(borrower_id),
    emp_length VARCHAR(20),
    emp_title VARCHAR(100)
);

-- Create Geography dimension table
CREATE TABLE dim_geography (
    state_code VARCHAR(5) PRIMARY KEY,
    state_name VARCHAR(50),
    region VARCHAR(20)
);

-- Create Date dimension table
CREATE TABLE dim_date (
    datekey VARCHAR(20) PRIMARY KEY,
    day INT,
    month INT,
    year INT,
    quarter INT,
    dayofweek VARCHAR(20),
    monthname VARCHAR(20),
    isweekend VARCHAR(1)
);

-- Create Loan Details dimension table
CREATE TABLE dim_loan_details (
    dim_loan_id INT PRIMARY KEY,
    term VARCHAR(20),
    loan_status VARCHAR(20),
    verification_status VARCHAR(30),
    purpose_id VARCHAR(10) REFERENCES dim_loan_purpose(purpose_id),
    grade_id VARCHAR(10) REFERENCES dim_loan_grade(grade_id)
);

-- Create Fact table
CREATE TABLE fact_loan (
    fact_loan_id INT PRIMARY KEY,
    loan_amount NUMERIC(15, 2),
    int_rate NUMERIC(5, 4),
    installment NUMERIC(10, 2),
    total_payment NUMERIC(15, 2),
    dti NUMERIC(5, 4),
    application_type VARCHAR(20),
    dim_loan_id INT REFERENCES dim_loan_details(dim_loan_id),
    borrower_id INT REFERENCES dim_customer(borrower_id),
    state_code VARCHAR(5) REFERENCES dim_geography(state_code),
    issue_date_id VARCHAR(20) REFERENCES dim_date(datekey),
    last_payment_date_id VARCHAR(20) REFERENCES dim_date(datekey),
    next_payment_date_id VARCHAR(20) REFERENCES dim_date(datekey),
    last_credit_pull_date_id VARCHAR(20) REFERENCES dim_date(datekey)
);
```

---

## 2. Key Business Queries & Insights

### 2.1 Loan Portfolio Performance (Broad KPIs)
**Business Question**: What is the overall financial health of our loan book?

```sql
SELECT 
    COUNT(fact_loan_id) AS total_applications,
    SUM(loan_amount) AS total_funded_amount,
    SUM(total_payment) AS total_received_amount,
    ROUND(AVG(int_rate) * 100, 2) AS avg_interest_rate_pct,
    ROUND(AVG(dti) * 100, 2) AS avg_dti_pct,
    -- Calculate share of healthy loans (Fully Paid or Current)
    ROUND(
        COUNT(CASE WHEN dld.loan_status IN ('Fully Paid', 'Current') THEN 1 END) * 100.0 / COUNT(*), 
        2
    ) AS good_loan_pct,
    -- Calculate share of defaults
    ROUND(
        COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(*), 
        2
    ) AS bad_loan_pct
FROM fact_loan fl
JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id;
```

---

### 2.2 Credit Risk Analysis by Rating Grade
**Business Question**: Are we pricing high-risk borrowers appropriately relative to their default rates?

```sql
SELECT 
    dlg.grade,
    COUNT(fl.fact_loan_id) AS total_loans,
    SUM(fl.loan_amount) AS total_funded,
    ROUND(AVG(fl.int_rate) * 100, 2) AS avg_int_rate_pct,
    -- Default rate for this grade
    ROUND(
        COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(*), 
        2
    ) AS default_rate_pct,
    -- Net recovery ratio (repayments collected vs. principal lent)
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

---

### 2.3 Borrower Profiles: Income & Home Ownership Risk
**Business Question**: How do borrower housing arrangements and income tiers correlate with defaults?

```sql
SELECT 
    dc.home_ownership,
    dc.income_category,
    COUNT(fl.fact_loan_id) AS total_loans,
    ROUND(AVG(fl.loan_amount), 2) AS avg_loan_size,
    ROUND(AVG(fl.dti) * 100, 2) AS avg_dti_pct,
    ROUND(
        COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(*), 
        2
    ) AS default_rate_pct
FROM fact_loan fl
JOIN dim_customer dc ON fl.borrower_id = dc.borrower_id
JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id
GROUP BY dc.home_ownership, dc.income_category
ORDER BY default_rate_pct DESC;
```

---

### 2.4 Geographic Risk Concentration
**Business Question**: Where is our capital concentrated geographically, and where are defaults spiking?

```sql
SELECT 
    dg.region,
    dg.state_name,
    COUNT(fl.fact_loan_id) AS loan_count,
    SUM(fl.loan_amount) AS total_funded,
    ROUND(
        COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(*), 
        2
    ) AS default_rate_pct,
    -- Percentage of total portfolio capital concentrated in this state
    ROUND(
        SUM(fl.loan_amount) * 100.0 / SUM(SUM(fl.loan_amount)) OVER(), 
        2
    ) AS portfolio_share_pct
FROM fact_loan fl
JOIN dim_geography dg ON fl.state_code = dg.state_code
JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id
GROUP BY dg.region, dg.state_name
ORDER BY total_funded DESC;
```

---

### 2.5 Monthly Originations & Growth (Month-over-Month)
**Business Question**: What is our loan volume growth trend month-over-month?

```sql
WITH monthly_metrics AS (
    SELECT 
        dt.year,
        dt.month,
        dt.monthname,
        COUNT(fl.fact_loan_id) AS loan_count,
        SUM(fl.loan_amount) AS monthly_funded
    FROM fact_loan fl
    JOIN dim_date dt ON fl.issue_date_id = dt.datekey
    GROUP BY dt.year, dt.month, dt.monthname
)
SELECT 
    year,
    monthname,
    loan_count,
    monthly_funded,
    -- Use LAG to calculate change from previous month
    ROUND(
        (monthly_funded - LAG(monthly_funded) OVER (ORDER BY year, month)) 
        * 100.0 / LAG(monthly_funded) OVER (ORDER BY year, month), 
        2
    ) AS mom_funded_growth_pct
FROM monthly_metrics
ORDER BY year, month;
```
