-- ============================================================================
-- PROJECT: Syntecxhub Banking Risk Analytics
-- SCRIPT: 05_geographic_analysis.sql
-- AUTHOR: Priya Pradeep Nakate
-- ROLE: Data Analytics Intern (Syntecxhub)

-- DESCRIPTION: Geographic Analysis. Evaluates lending volumes, repayment ratios, 
--              and defaults state-by-state and by macro-region.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. STATE-WISE PERFORMANCE & RISK PROFILE
-- ----------------------------------------------------------------------------
SELECT 
    dg.state_code,
    dg.state_name,
    dg.region,
    COUNT(fl.fact_loan_id) AS total_applications,
    SUM(fl.loan_amount) AS total_funded,
    SUM(fl.total_payment) AS total_received,
    ROUND(COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(fl.fact_loan_id), 2) AS default_rate_pct,
    ROUND((SUM(fl.total_payment) / NULLIF(SUM(fl.loan_amount), 0)) * 100, 2) AS ROI_pct
FROM fact_loan fl
JOIN dim_geography dg ON fl.state_code = dg.state_code
JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id
GROUP BY dg.state_code, dg.state_name, dg.region
ORDER BY total_funded DESC;

-- ----------------------------------------------------------------------------
-- 2. TOP 10 STATES BY FUNDED AMOUNT (WITH DEFAULT CONCENTRATIONS)
-- ----------------------------------------------------------------------------
SELECT 
    dg.state_name,
    COUNT(fl.fact_loan_id) AS total_applications,
    SUM(fl.loan_amount) AS total_funded,
    ROUND(COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(fl.fact_loan_id), 2) AS default_rate_pct,
    -- Market Share
    ROUND(SUM(fl.loan_amount) * 100.0 / SUM(SUM(fl.loan_amount)) OVER(), 2) AS portfolio_share_pct
FROM fact_loan fl
JOIN dim_geography dg ON fl.state_code = dg.state_code
JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id
GROUP BY dg.state_name
ORDER BY total_funded DESC
LIMIT 10;

-- ----------------------------------------------------------------------------
-- 3. REGIONAL RISK & PERFORMANCE ANALYSIS
-- ----------------------------------------------------------------------------
SELECT 
    dg.region,
    COUNT(fl.fact_loan_id) AS total_applications,
    SUM(fl.loan_amount) AS total_funded,
    SUM(fl.total_payment) AS total_received,
    SUM(fl.total_payment) - SUM(fl.loan_amount) AS net_profit_loss,
    ROUND(COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(fl.fact_loan_id), 2) AS default_rate_pct,
    ROUND((SUM(fl.total_payment) / NULLIF(SUM(fl.loan_amount), 0)) * 100, 2) AS ROI_pct
FROM fact_loan fl
JOIN dim_geography dg ON fl.state_code = dg.state_code
JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id
GROUP BY dg.region
ORDER BY total_funded DESC;

-- ----------------------------------------------------------------------------
-- 4. HIGH RISK STATE COHORTS
--    States with default rates higher than the national average
-- ----------------------------------------------------------------------------
WITH national_stats AS (
    SELECT COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(fl.fact_loan_id) AS avg_default_rate
    FROM fact_loan fl
    JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id
)
SELECT 
    dg.state_name,
    dg.region,
    COUNT(fl.fact_loan_id) AS total_applications,
    SUM(fl.loan_amount) AS total_funded,
    ROUND(COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(fl.fact_loan_id), 2) AS state_default_rate_pct,
    ROUND((SELECT avg_default_rate FROM national_stats), 2) AS national_avg_default_rate_pct,
    ROUND(COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(fl.fact_loan_id) - (SELECT avg_default_rate FROM national_stats), 2) AS variance_pct
FROM fact_loan fl
JOIN dim_geography dg ON fl.state_code = dg.state_code
JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id
GROUP BY dg.state_name, dg.region
HAVING COUNT(fl.fact_loan_id) >= 50 AND COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(fl.fact_loan_id) > (SELECT avg_default_rate FROM national_stats)
ORDER BY variance_pct DESC;
