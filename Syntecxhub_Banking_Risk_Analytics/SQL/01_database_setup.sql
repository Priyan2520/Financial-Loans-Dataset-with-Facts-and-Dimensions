-- ============================================================================
-- PROJECT: Syntecxhub Banking Risk Analytics
-- SCRIPT: 01_database_setup.sql
-- AUTHOR: Priya Pradeep Nakate
-- ROLE: Senior Data Analyst & SQL Architect
-- DESCRIPTION: Creates the physical database schema (Star Schema),
--              defines PK/FK constraints, check constraints, and indexes.
-- DATABASE SYSTEM: PostgreSQL / SQL Server / Oracle compatible
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. DROP TABLES (IF EXISTS) FOR CLEAN RE-RUNS
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS fact_loan;
DROP TABLE IF EXISTS dim_loan_details;
DROP TABLE IF EXISTS dim_loan_purpose;
DROP TABLE IF EXISTS dim_loan_grade;
DROP TABLE IF EXISTS dim_employment;
DROP TABLE IF EXISTS dim_customer;
DROP TABLE IF EXISTS dim_geography;
DROP TABLE IF EXISTS dim_date;

-- ----------------------------------------------------------------------------
-- 2. CREATE DIMENSION TABLES
-- ----------------------------------------------------------------------------

-- A. Date Dimension Table
CREATE TABLE dim_date (
    datekey VARCHAR(20) PRIMARY KEY,
    day INT NOT NULL CHECK (day BETWEEN 1 AND 31),
    month INT NOT NULL CHECK (month BETWEEN 1 AND 12),
    year INT NOT NULL CHECK (year >= 2000),
    quarter INT NOT NULL CHECK (quarter BETWEEN 1 AND 4),
    dayofweek VARCHAR(15) NOT NULL,
    monthname VARCHAR(15) NOT NULL,
    isweekend CHAR(1) NOT NULL CHECK (isweekend IN ('Y', 'N'))
);

-- B. Geography Dimension Table
CREATE TABLE dim_geography (
    state_code CHAR(2) PRIMARY KEY,
    state_name VARCHAR(50) NOT NULL,
    region VARCHAR(20) NOT NULL CHECK (region IN ('Northeast', 'Midwest', 'South', 'West', 'Unknown'))
);

-- C. Customer Dimension Table
CREATE TABLE dim_customer (
    borrower_id BIGINT PRIMARY KEY,
    annual_income DECIMAL(15, 2) NOT NULL CHECK (annual_income >= 0),
    home_ownership VARCHAR(20) NOT NULL,
    income_category VARCHAR(10) NOT NULL CHECK (income_category IN ('Low', 'Medium', 'High'))
);

-- D. Employment Dimension Table
CREATE TABLE dim_employment (
    borrower_id BIGINT PRIMARY KEY,
    emp_title VARCHAR(250) NOT NULL DEFAULT 'Unknown',
    emp_length VARCHAR(20) NOT NULL DEFAULT 'Unknown',
    FOREIGN KEY (borrower_id) REFERENCES dim_customer(borrower_id) ON DELETE CASCADE
);

-- E. Loan Purpose Dimension Table
CREATE TABLE dim_loan_purpose (
    purpose_id CHAR(3) PRIMARY KEY,
    purpose VARCHAR(50) UNIQUE NOT NULL
);

-- F. Loan Grade Dimension Table
CREATE TABLE dim_loan_grade (
    grade_id CHAR(3) PRIMARY KEY,
    grade CHAR(1) NOT NULL CHECK (grade BETWEEN 'A' AND 'G'),
    sub_grade CHAR(2) UNIQUE NOT NULL
);

-- G. Loan Details Dimension Table
CREATE TABLE dim_loan_details (
    dim_loan_id BIGINT PRIMARY KEY,
    term VARCHAR(15) NOT NULL,
    loan_status VARCHAR(20) NOT NULL CHECK (loan_status IN ('Fully Paid', 'Charged Off', 'Current')),
    verification_status VARCHAR(20) NOT NULL,
    purpose_id CHAR(3) NOT NULL,
    grade_id CHAR(3) NOT NULL,
    FOREIGN KEY (purpose_id) REFERENCES dim_loan_purpose(purpose_id),
    FOREIGN KEY (grade_id) REFERENCES dim_loan_grade(grade_id)
);

-- ----------------------------------------------------------------------------
-- 3. CREATE FACT TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE fact_loan (
    fact_loan_id BIGINT PRIMARY KEY,
    borrower_id BIGINT NOT NULL,
    dim_loan_id BIGINT NOT NULL,
    state_code CHAR(2) NOT NULL,
    issue_date_id VARCHAR(20) NOT NULL,
    last_payment_date_id VARCHAR(20) NOT NULL,
    next_payment_date_id VARCHAR(20) NOT NULL,
    last_credit_pull_date_id VARCHAR(20) NOT NULL,
    loan_amount DECIMAL(15, 2) NOT NULL CHECK (loan_amount > 0),
    int_rate DECIMAL(5, 4) NOT NULL CHECK (int_rate >= 0),
    installment DECIMAL(10, 2) NOT NULL CHECK (installment >= 0),
    total_payment DECIMAL(15, 2) NOT NULL CHECK (total_payment >= 0),
    dti DECIMAL(5, 4) NOT NULL CHECK (dti BETWEEN 0.0 AND 1.0),
    application_type VARCHAR(15) NOT NULL DEFAULT 'INDIVIDUAL',
    
    -- Referential Integrity Constraints
    FOREIGN KEY (borrower_id) REFERENCES dim_customer(borrower_id),
    FOREIGN KEY (dim_loan_id) REFERENCES dim_loan_details(dim_loan_id),
    FOREIGN KEY (state_code) REFERENCES dim_geography(state_code),
    FOREIGN KEY (issue_date_id) REFERENCES dim_date(datekey),
    FOREIGN KEY (last_payment_date_id) REFERENCES dim_date(datekey),
    FOREIGN KEY (next_payment_date_id) REFERENCES dim_date(datekey),
    FOREIGN KEY (last_credit_pull_date_id) REFERENCES dim_date(datekey)
);

-- ----------------------------------------------------------------------------
-- 4. CREATE INDEXES FOR QUERY OPTIMIZATION
-- ----------------------------------------------------------------------------
-- High cardinality FK indexes to optimize joins
CREATE INDEX idx_fact_loan_borrower ON fact_loan(borrower_id);
CREATE INDEX idx_fact_loan_dim_loan ON fact_loan(dim_loan_id);
CREATE INDEX idx_fact_loan_state ON fact_loan(state_code);
CREATE INDEX idx_fact_loan_issue_date ON fact_loan(issue_date_id);
CREATE INDEX idx_fact_loan_last_pay_date ON fact_loan(last_payment_date_id);

-- Sub-grade lookup index
CREATE INDEX idx_loan_details_grade ON dim_loan_details(grade_id);
CREATE INDEX idx_loan_details_purpose ON dim_loan_details(purpose_id);

print 'Database Star Schema Setup completed successfully!'
