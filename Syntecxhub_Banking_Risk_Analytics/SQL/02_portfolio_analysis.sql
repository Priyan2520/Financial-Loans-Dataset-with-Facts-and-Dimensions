-- ============================================================================
-- PROJECT: Syntecxhub Banking Risk Analytics
-- SCRIPT: 02_portfolio_analysis.sql
-- AUTHOR: Priya Pradeep Nakate
-- ROLE: Senior Data Analyst & SQL Architect
-- DESCRIPTION: Computes loan portfolio performance KPIs and provides the 
--              Good vs Bad Loan segmentations.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. LOAN PORTFOLIO OVERALL KPIs
-- ----------------------------------------------------------------------------
SELECT 
    COUNT(fact_loan_id) AS total_loan_applications,
    SUM(loan_amount) AS total_funded_amount,
    SUM(total_payment) AS total_amount_received,
    ROUND(AVG(int_rate) * 100, 2) AS avg_interest_rate_pct,
    ROUND(AVG(dti) * 100, 2) AS avg_dti_pct
FROM fact_loan;

-- ----------------------------------------------------------------------------
-- 2. PORTFOLIO BREAKDOWN BY LOAN STATUS
-- ----------------------------------------------------------------------------
SELECT 
    dld.loan_status,
    COUNT(fl.fact_loan_id) AS loan_count,
    ROUND(COUNT(fl.fact_loan_id) * 100.0 / SUM(COUNT(fl.fact_loan_id)) OVER(), 2) AS loan_percentage,
    SUM(fl.loan_amount) AS total_funded_amount,
    SUM(fl.total_payment) AS total_amount_received,
    ROUND(AVG(fl.int_rate) * 100, 2) AS avg_interest_rate_pct,
    ROUND(AVG(fl.dti) * 100, 2) AS avg_dti_pct
FROM fact_loan fl
JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id
GROUP BY dld.loan_status
ORDER BY loan_count DESC;

-- ----------------------------------------------------------------------------
-- 3. GOOD LOAN VS BAD LOAN METRICS
-- ----------------------------------------------------------------------------
-- Good Loans = "Fully Paid" and "Current"
-- Bad Loans = "Charged Off"

SELECT
    CASE 
        WHEN dld.loan_status IN ('Fully Paid', 'Current') THEN 'Good Loan'
        WHEN dld.loan_status = 'Charged Off' THEN 'Bad Loan'
        ELSE 'Other'
    END AS loan_category,
    COUNT(fl.fact_loan_id) AS loan_applications,
    ROUND(COUNT(fl.fact_loan_id) * 100.0 / SUM(COUNT(fl.fact_loan_id)) OVER(), 2) AS loan_percentage,
    SUM(fl.loan_amount) AS total_funded_amount,
    SUM(fl.total_payment) AS total_amount_received,
    -- Financial Recovery and Yield Calculations
    ROUND((SUM(fl.total_payment) / SUM(fl.loan_amount)) * 100, 2) AS payment_funded_ratio_pct
FROM fact_loan fl
JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id
GROUP BY 
    CASE 
        WHEN dld.loan_status IN ('Fully Paid', 'Current') THEN 'Good Loan'
        WHEN dld.loan_status = 'Charged Off' THEN 'Bad Loan'
        ELSE 'Other'
    END;

-- ----------------------------------------------------------------------------
-- 4. COMPARATIVE SUMMARY: GOOD VS BAD LOAN KPIs
-- ----------------------------------------------------------------------------
SELECT
    -- Good Loan KPIs
    SUM(CASE WHEN dld.loan_status IN ('Fully Paid', 'Current') THEN fl.loan_amount ELSE 0 END) AS good_loan_funded_amount,
    SUM(CASE WHEN dld.loan_status IN ('Fully Paid', 'Current') THEN fl.total_payment ELSE 0 END) AS good_loan_amount_received,
    COUNT(CASE WHEN dld.loan_status IN ('Fully Paid', 'Current') THEN fl.fact_loan_id ELSE NULL END) AS good_loan_applications,
    
    -- Bad Loan KPIs
    SUM(CASE WHEN dld.loan_status = 'Charged Off' THEN fl.loan_amount ELSE 0 END) AS bad_loan_funded_amount,
    SUM(CASE WHEN dld.loan_status = 'Charged Off' THEN fl.total_payment ELSE 0 END) AS bad_loan_amount_received,
    COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN fl.fact_loan_id ELSE NULL END) AS bad_loan_applications,
    
    -- Defaulter and recovery rates
    ROUND(COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN fl.fact_loan_id ELSE NULL END) * 100.0 / COUNT(fl.fact_loan_id), 2) AS default_rate_pct,
    ROUND(SUM(CASE WHEN dld.loan_status = 'Charged Off' THEN fl.total_payment ELSE 0 END) * 100.0 / 
          NULLIF(SUM(CASE WHEN dld.loan_status = 'Charged Off' THEN fl.loan_amount ELSE 0 END), 0), 2) AS bad_loan_recovery_rate_pct
FROM fact_loan fl
JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id;
