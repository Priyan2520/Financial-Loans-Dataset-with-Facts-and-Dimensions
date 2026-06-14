-- ============================================================================
-- PROJECT: Syntecxhub Banking Risk Analytics
-- SCRIPT: 03_customer_segmentation.sql
-- AUTHOR: Priya Pradeep Nakate
-- ROLE: Senior Data Analyst & SQL Architect
-- DESCRIPTION: Customer Segmentation Analysis. Identifies the most profitable 
--              customer tiers and the highest-risk cohorts.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. ANALYSIS BY INCOME GROUPS (Low, Medium, High)
-- ----------------------------------------------------------------------------
SELECT 
    dc.income_category,
    COUNT(fl.fact_loan_id) AS total_applications,
    SUM(fl.loan_amount) AS total_funded,
    SUM(fl.total_payment) AS total_received,
    -- Profitability: Net Yield (Total Paid - Total Funded)
    SUM(fl.total_payment) - SUM(fl.loan_amount) AS net_profit_loss,
    -- Profitability margin: Received to Funded ratio
    ROUND((SUM(fl.total_payment) / NULLIF(SUM(fl.loan_amount), 0)) * 100, 2) AS ROI_pct,
    -- Default Rate: % of Charged-off loans
    ROUND(COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(fl.fact_loan_id), 2) AS default_rate_pct,
    ROUND(AVG(fl.dti) * 100, 2) AS avg_dti_pct
FROM fact_loan fl
JOIN dim_customer dc ON fl.borrower_id = dc.borrower_id
JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id
GROUP BY dc.income_category
ORDER BY total_funded DESC;

-- ----------------------------------------------------------------------------
-- 2. ANALYSIS BY HOME OWNERSHIP STATUS
-- ----------------------------------------------------------------------------
SELECT 
    dc.home_ownership,
    COUNT(fl.fact_loan_id) AS total_applications,
    SUM(fl.loan_amount) AS total_funded,
    SUM(fl.total_payment) AS total_received,
    SUM(fl.total_payment) - SUM(fl.loan_amount) AS net_profit_loss,
    ROUND((SUM(fl.total_payment) / NULLIF(SUM(fl.loan_amount), 0)) * 100, 2) AS ROI_pct,
    ROUND(COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(fl.fact_loan_id), 2) AS default_rate_pct
FROM fact_loan fl
JOIN dim_customer dc ON fl.borrower_id = dc.borrower_id
JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id
GROUP BY dc.home_ownership
ORDER BY total_applications DESC;

-- ----------------------------------------------------------------------------
-- 3. ANALYSIS BY EMPLOYMENT DURATION
-- ----------------------------------------------------------------------------
SELECT 
    de.emp_length,
    COUNT(fl.fact_loan_id) AS total_applications,
    SUM(fl.loan_amount) AS total_funded,
    SUM(fl.total_payment) AS total_received,
    SUM(fl.total_payment) - SUM(fl.loan_amount) AS net_profit_loss,
    ROUND(COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(fl.fact_loan_id), 2) AS default_rate_pct,
    ROUND(AVG(fl.int_rate) * 100, 2) AS avg_int_rate_pct
FROM fact_loan fl
JOIN dim_employment de ON fl.borrower_id = de.borrower_id
JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id
GROUP BY de.emp_length
ORDER BY total_applications DESC;

-- ----------------------------------------------------------------------------
-- 4. BUSINESS QUESTION: WHICH CUSTOMERS ARE MOST PROFITABLE?
--    Defining Profitability as ROI_pct & absolute Net Profit
-- ----------------------------------------------------------------------------
SELECT 
    dc.income_category,
    dc.home_ownership,
    COUNT(fl.fact_loan_id) AS total_applications,
    SUM(fl.loan_amount) AS total_funded,
    SUM(fl.total_payment) AS total_received,
    SUM(fl.total_payment) - SUM(fl.loan_amount) AS net_profit_loss,
    ROUND((SUM(fl.total_payment) / NULLIF(SUM(fl.loan_amount), 0)) * 100, 2) AS ROI_pct,
    ROUND(COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(fl.fact_loan_id), 2) AS default_rate_pct
FROM fact_loan fl
JOIN dim_customer dc ON fl.borrower_id = dc.borrower_id
JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id
GROUP BY dc.income_category, dc.home_ownership
ORDER BY ROI_pct DESC, net_profit_loss DESC
LIMIT 10;

-- ----------------------------------------------------------------------------
-- 5. BUSINESS QUESTION: WHICH CUSTOMERS ARE HIGHEST RISK?
--    Defining Risk as Default Rate (Charged Off %)
-- ----------------------------------------------------------------------------
SELECT 
    dc.income_category,
    dc.home_ownership,
    de.emp_length,
    COUNT(fl.fact_loan_id) AS total_applications,
    SUM(fl.loan_amount) AS total_funded,
    ROUND(COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(fl.fact_loan_id), 2) AS default_rate_pct,
    ROUND(AVG(fl.dti) * 100, 2) AS avg_dti_pct,
    ROUND(AVG(fl.int_rate) * 100, 2) AS avg_interest_rate_pct
FROM fact_loan fl
JOIN dim_customer dc ON fl.borrower_id = dc.borrower_id
JOIN dim_employment de ON fl.borrower_id = de.borrower_id
JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id
GROUP BY dc.income_category, dc.home_ownership, de.emp_length
HAVING COUNT(fl.fact_loan_id) >= 100 -- Filter out small samples for statistical validity
ORDER BY default_rate_pct DESC
LIMIT 10;
