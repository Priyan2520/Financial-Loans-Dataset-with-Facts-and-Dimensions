-- ============================================================================
-- PROJECT: Syntecxhub Banking Risk Analytics
-- SCRIPT: 06_monthly_trends.sql
-- AUTHOR: Priya Pradeep Nakate
-- ROLE: Senior Data Analyst & SQL Architect
-- DESCRIPTION: Monthly Trends & Month-over-Month (MoM) Growth Analysis.
--              Utilizes window functions (LAG) to calculate growth dynamics.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. BASIC MONTHLY PORTFOLIO DYNAMICS
-- ----------------------------------------------------------------------------
SELECT 
    dd.year,
    dd.month,
    MAX(dd.monthname) AS month_name, -- Group by number, pull string
    COUNT(fl.fact_loan_id) AS total_applications,
    SUM(fl.loan_amount) AS total_funded,
    SUM(fl.total_payment) AS total_received,
    ROUND(AVG(fl.int_rate) * 100, 2) AS avg_int_rate_pct,
    ROUND(AVG(fl.dti) * 100, 2) AS avg_dti_pct
FROM fact_loan fl
JOIN dim_date dd ON fl.issue_date_id = dd.datekey
GROUP BY dd.year, dd.month
ORDER BY dd.year, dd.month;

-- ----------------------------------------------------------------------------
-- 2. MONTH-OVER-MONTH (MoM) GROWTH ANALYSIS
--    Computes MoM Application Count and Funded Amount Growth using LAG
-- ----------------------------------------------------------------------------
WITH monthly_metrics AS (
    SELECT 
        dd.year,
        dd.month,
        MAX(dd.monthname) AS month_name,
        COUNT(fl.fact_loan_id) AS apps,
        SUM(fl.loan_amount) AS funded,
        SUM(fl.total_payment) AS received
    FROM fact_loan fl
    JOIN dim_date dd ON fl.issue_date_id = dd.datekey
    GROUP BY dd.year, dd.month
)
SELECT 
    year,
    month,
    month_name,
    apps AS total_applications,
    -- Lagged applications for comparison
    LAG(apps, 1) OVER (ORDER BY year, month) AS prev_month_apps,
    -- MoM applications growth rate
    ROUND(
        (apps - LAG(apps, 1) OVER (ORDER BY year, month)) * 100.0 / 
        NULLIF(LAG(apps, 1) OVER (ORDER BY year, month), 0), 
        2
    ) AS mom_apps_growth_pct,
    
    funded AS total_funded,
    -- Lagged funding for comparison
    LAG(funded, 1) OVER (ORDER BY year, month) AS prev_month_funded,
    -- MoM funding growth rate
    ROUND(
        (funded - LAG(funded, 1) OVER (ORDER BY year, month)) * 100.0 / 
        NULLIF(LAG(funded, 1) OVER (ORDER BY year, month), 0), 
        2
    ) AS mom_funding_growth_pct,
    
    received AS total_received
FROM monthly_metrics
ORDER BY year, month;

-- ----------------------------------------------------------------------------
-- 3. RUNNING TOTALS (CUMULATIVE PERFORMANCE) OVER TIME
-- ----------------------------------------------------------------------------
WITH monthly_metrics AS (
    SELECT 
        dd.year,
        dd.month,
        MAX(dd.monthname) AS month_name,
        COUNT(fl.fact_loan_id) AS apps,
        SUM(fl.loan_amount) AS funded,
        SUM(fl.total_payment) AS received
    FROM fact_loan fl
    JOIN dim_date dd ON fl.issue_date_id = dd.datekey
    GROUP BY dd.year, dd.month
)
SELECT 
    year,
    month,
    month_name,
    apps AS monthly_applications,
    SUM(apps) OVER (ORDER BY year, month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total_applications,
    funded AS monthly_funded,
    SUM(funded) OVER (ORDER BY year, month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total_funded,
    received AS monthly_received,
    SUM(received) OVER (ORDER BY year, month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total_received
FROM monthly_metrics
ORDER BY year, month;
