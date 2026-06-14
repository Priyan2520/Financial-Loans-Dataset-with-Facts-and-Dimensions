-- ============================================================================
-- PROJECT: Syntecxhub Banking Risk Analytics
-- SCRIPT: 04_risk_and_default_analysis.sql
-- AUTHOR: Priya Pradeep Nakate
-- ROLE: Senior Data Analyst & SQL Architect
-- DESCRIPTION: Credit Risk and Default Analysis. Analyzes risk correlation with 
--              Credit Grades, DTI bands, and Interest Rate tiers.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. RISK ANALYSIS BY CREDIT GRADE & SUB-GRADE
-- ----------------------------------------------------------------------------
SELECT 
    dlg.grade,
    dlg.sub_grade,
    COUNT(fl.fact_loan_id) AS total_applications,
    SUM(fl.loan_amount) AS total_funded,
    SUM(fl.total_payment) AS total_received,
    ROUND(COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(fl.fact_loan_id), 2) AS default_rate_pct,
    ROUND(AVG(fl.int_rate) * 100, 2) AS avg_interest_rate_pct,
    ROUND(AVG(fl.dti) * 100, 2) AS avg_dti_pct
FROM fact_loan fl
JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id
JOIN dim_loan_grade dlg ON dld.grade_id = dlg.grade_id
GROUP BY dlg.grade, dlg.sub_grade
ORDER BY dlg.grade, dlg.sub_grade;

-- ----------------------------------------------------------------------------
-- 2. RISK ANALYSIS BY DEBT-TO-INCOME (DTI) BUCKETS
-- ----------------------------------------------------------------------------
SELECT 
    CASE 
        WHEN fl.dti < 0.05 THEN '00-05% (Very Low)'
        WHEN fl.dti < 0.10 THEN '05-10% (Low)'
        WHEN fl.dti < 0.15 THEN '10-15% (Moderate)'
        WHEN fl.dti < 0.20 THEN '15-20% (Medium)'
        WHEN fl.dti < 0.25 THEN '20-25% (High)'
        ELSE '25-30% (Critical)'
    END AS dti_bucket,
    COUNT(fl.fact_loan_id) AS total_applications,
    SUM(fl.loan_amount) AS total_funded,
    ROUND(COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(fl.fact_loan_id), 2) AS default_rate_pct,
    ROUND(AVG(fl.int_rate) * 100, 2) AS avg_interest_rate_pct
FROM fact_loan fl
JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id
GROUP BY 
    CASE 
        WHEN fl.dti < 0.05 THEN '00-05% (Very Low)'
        WHEN fl.dti < 0.10 THEN '05-10% (Low)'
        WHEN fl.dti < 0.15 THEN '10-15% (Moderate)'
        WHEN fl.dti < 0.20 THEN '15-20% (Medium)'
        WHEN fl.dti < 0.25 THEN '20-25% (High)'
        ELSE '25-30% (Critical)'
    END
ORDER BY dti_bucket;

-- ----------------------------------------------------------------------------
-- 3. RISK ANALYSIS BY INTEREST RATE BUCKETS
-- ----------------------------------------------------------------------------
SELECT 
    CASE 
        WHEN fl.int_rate < 0.07 THEN 'Under 7%'
        WHEN fl.int_rate < 0.10 THEN '07% - 10%'
        WHEN fl.int_rate < 0.13 THEN '10% - 13%'
        WHEN fl.int_rate < 0.16 THEN '13% - 16%'
        WHEN fl.int_rate < 0.20 THEN '16% - 20%'
        ELSE 'Above 20%'
    END AS interest_rate_tier,
    COUNT(fl.fact_loan_id) AS total_applications,
    SUM(fl.loan_amount) AS total_funded,
    ROUND(COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(fl.fact_loan_id), 2) AS default_rate_pct,
    ROUND(AVG(fl.dti) * 100, 2) AS avg_dti_pct
FROM fact_loan fl
JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id
GROUP BY 
    CASE 
        WHEN fl.int_rate < 0.07 THEN 'Under 7%'
        WHEN fl.int_rate < 0.10 THEN '07% - 10%'
        WHEN fl.int_rate < 0.13 THEN '10% - 13%'
        WHEN fl.int_rate < 0.16 THEN '13% - 16%'
        WHEN fl.int_rate < 0.20 THEN '16% - 20%'
        ELSE 'Above 20%'
    END
ORDER BY interest_rate_tier;

-- ----------------------------------------------------------------------------
-- 4. RELATIONSHIP: LOAN SIZE VS. DEFAULT RISK & REPAYMENT RATIO
-- ----------------------------------------------------------------------------
SELECT 
    CASE 
        WHEN fl.loan_amount < 5000 THEN 'Micro Loans (<$5k)'
        WHEN fl.loan_amount < 15000 THEN 'Small Loans ($5k - $15k)'
        WHEN fl.loan_amount < 25000 THEN 'Medium Loans ($15k - $25k)'
        ELSE 'Large Loans (>$25k)'
    END AS loan_size_tier,
    COUNT(fl.fact_loan_id) AS total_applications,
    SUM(fl.loan_amount) AS total_funded,
    ROUND(COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(fl.fact_loan_id), 2) AS default_rate_pct,
    -- Performance metrics (Net payment relative to funding)
    ROUND((SUM(fl.total_payment) / NULLIF(SUM(fl.loan_amount), 0)) * 100, 2) AS recovery_ratio_pct
FROM fact_loan fl
JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id
GROUP BY 
    CASE 
        WHEN fl.loan_amount < 5000 THEN 'Micro Loans (<$5k)'
        WHEN fl.loan_amount < 15000 THEN 'Small Loans ($5k - $15k)'
        WHEN fl.loan_amount < 25000 THEN 'Medium Loans ($15k - $25k)'
        ELSE 'Large Loans (>$25k)'
    END
ORDER BY default_rate_pct DESC;
