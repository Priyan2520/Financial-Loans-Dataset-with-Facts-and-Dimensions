# Banking Risk Analytics & Loan Performance Insights Report

**Project**: Syntecxhub Banking Risk Analytics  
**Executive Sponsor**: Priya Pradeep Nakate, Syntecxhub  
**Prepared By**: Senior Data Analyst & Credit Risk Consultant  
**Date**: 2026-06-11  

---

## Executive Summary
This report analyzes a loan portfolio of **38,576 loans** representing **$435.76M in total disbursements**. While the overall portfolio remains profitable with **$473.07M in collections** (yielding a net gross surplus of **$37.31M**), the aggregate default rate stands at **13.82%** (5,333 charged-off loans). 

This report provides **25 detailed, data-driven business insights** grouped into 8 operational categories to guide credit policy adjustments, optimize loan pricing, and mitigate future defaults.

---

## 1. Portfolio Yield & Recoveries

### Insight 1: Gross Cash Flow Health
- **Metric**: $473,070,933.00 total received vs. $435,757,075.00 total funded.
- **Analysis**: The portfolio has generated a positive gross yield of **8.56%** over the active period, proving that interest income from good loans successfully offsets default write-offs.

### Insight 2: High Default Rate Baseline
- **Metric**: Portfolio default rate is **13.82%** (5,333 charged-off loans out of 38,576).
- **Analysis**: An aggregate default rate of nearly 14% is typical for sub-prime or unsecured retail credit, but exceeds standard prime bank thresholds (usually 2% to 4%). This indicates the institution is operating in a high-yield, high-risk consumer lending market.

### Insight 3: Robust Collections Recovery
- **Metric**: Default recovery rate of **56.90%**.
- **Analysis**: Collections successfully recover 56.9% of the principal and interest on charged-off loans. This strong recovery performance is a crucial buffer, preventing net capital losses and stabilizing overall portfolio returns.

---

## 2. Credit Grade & Underwriting Risk

### Insight 4: Steep Credit Grade Risk Efficacy
- **Metric**: Default rate rises from **5.70%** (Grade A) to **11.50%** (Grade B), **16.02%** (Grade C), and reaches **31.31%** (Grade G).
- **Analysis**: The proprietary underwriting grades are highly effective at sorting risk. The risk of default increases almost six-fold between the highest and lowest credit grades.

### Insight 5: Grade D-G Loss Concentrations
- **Metric**: Grades D, E, F, and G combine for **9,309 loans** and exhibit an average default rate of **23.95%**.
- **Analysis**: While representing only 24% of the total loan book, these lower grades account for a disproportionate share of defaults. Underwriting criteria for grades below C5 need immediate tightening.

### Insight 6: DTI Flatline Across Grades
- **Metric**: Average DTI is **12.04%** for Grade A and **14.06%** for Grade G.
- **Analysis**: Despite Grade G having six times the default rate of Grade A, their average DTI ratios differ by only 202 basis points. This indicates that factors other than debt service ratios (e.g., credit history, payment defaults, employment tenure) drive credit grading.

### Insight 7: Grade G Pricing Yield Squeeze
- **Metric**: Grade G average interest rate is **21.40%** vs. a default rate of **31.31%**.
- **Analysis**: The bank charges 21.40% on Grade G loans, but experiences a 31.31% write-off rate. After adjusting for recoveries, Grade G represents a net-loss segment. The bank is underpricing its highest-risk segment.

---

## 3. Loan Term & Pricing Dynamics

### Insight 8: Term Risk Disparity
- **Metric**: 60-month term default rate is **22.34%** vs. 36-month default rate of **10.71%**.
- **Analysis**: Long-term loans carry more than double the default risk of short-term loans. Borrowers on 5-year schedules have a significantly higher exposure to life events (unemployment, divorce) that trigger defaults.

### Insight 9: Term Pricing Mismatch
- **Metric**: 60-month average interest rate is **14.83%** (pricing yield spread of +380 bps over 36-month at 11.03%).
- **Analysis**: The bank charges only 3.8% more for a product that is 11.6% more likely to default. This represents a serious structural pricing mismatch. 60-month rates must be increased or credit standards elevated.

### Insight 10: 60-Month Volume Concentration
- **Metric**: 60-month loans account for **10,339 originations** ($117M funded).
- **Analysis**: With nearly a quarter of all capital deployed in this high-default, underpriced 60-month segment, the bank has a structural vulnerability to macroeconomic downturns.

---

## 4. Home Ownership & Collateral Risk

### Insight 11: Renters Represent Elevated Risk
- **Metric**: Renters account for **18,439 loans** with a default rate of **14.57%**.
- **Analysis**: Renters represent the largest group of borrowers but have a higher default rate than homeowners. This is linked to their lower average annual income ($57.9k).

### Insight 12: Mortgagers Provide Volume and Stability
- **Metric**: Mortgagers account for **17,198 loans** with a default rate of **12.97%** and an average income of **$83,763**.
- **Analysis**: Homeowners with mortgages are the most stable high-volume segment, combining strong capacity (highest average income) with lower default rates.

### Insight 13: Own Homeowners Underperform Mortgagers
- **Metric**: Borrowers who own their homes outright have a default rate of **13.99%** (avg income $60.5k).
- **Analysis**: Counter-intuitively, outright homeowners default at a higher rate (+102 bps) than borrowers paying a mortgage. This correlates with lower average incomes ($60.5k vs $83.8k), suggesting that "own" status may represent older or asset-rich but cash-poor demographics.

---

## 5. Debt-To-Income (DTI) Leverage

### Insight 14: Linear Risk Scaling up to 25% DTI
- **Metric**: Default rate escalates from **11.69%** (DTI 0-5%) to **12.11%** (5-10%), **13.87%** (10-15%), **14.96%** (15-20%), and peaks at **15.93%** (20-25%).
- **Analysis**: Risk correlates strongly with leverage. As monthly debt payments consume more of a borrower's income, default probabilities rise systematically.

### Insight 15: The Critical DTI Threshold
- **Metric**: Default rate jumps by **176 basis points** when crossing the 10% DTI threshold (from 12.11% to 13.87%).
- **Analysis**: 10% DTI represents a critical credit tipping point. Underwriting rules should introduce additional documentation or rate premiums for borrowers exceeding this limit.

### Insight 16: Compensating Factor Bias in DTI >25%
- **Metric**: Default rate drops to **12.23%** in the 25-30% DTI bucket.
- **Analysis**: This decline represents selection bias. Underwriters only approve borrowers with very high DTIs (>25%) if they possess exceptionally strong compensating factors (e.g. co-signers, clean credit histories, or high cash reserves), which results in a lower-than-average default rate.

---

## 6. Annual Income Segmentation

### Insight 17: Low-Income Segment Vulnerability
- **Metric**: Low-income borrowers (<$50k) exhibit a default rate of **16.10%** (13,934 loans).
- **Analysis**: This segment has the lowest financial margin for error. Small income disruptions lead directly to debt service failures.

### Insight 18: High-Income Capacity Buffer
- **Metric**: High-income borrowers (>$100k) have a default rate of **10.43%** (5,636 loans).
- **Analysis**: High-income borrowers are the safest credit segment, showing a 35% lower default rate compared to low-income borrowers.

### Insight 19: High-Income Loan Sizes
- **Metric**: High-income average loan size is **$16,595** vs. low-income average of **$7,870**.
- **Analysis**: High-income borrowers absorb larger loans while maintaining lower default rates. The bank should focus marketing efforts on this segment to expand balance sheets safely.

---

## 7. Geographic Analysis

### Insight 20: West Region Risk Concentration
- **Metric**: West region has the highest default rate at **15.12%** ($125M funded).
- **Analysis**: Economic factors or looser regional underwriting in the West (driven by states like CA, NV) have created a risk concentration. Regional risk metrics need adjustment.

### Insight 21: Northeast Region Stability
- **Metric**: Northeast has the lowest default rate at **12.71%** ($107.4M funded).
- **Analysis**: The Northeast represents the most stable portfolio segment. The bank should seek to expand market share in NY, PA, and NJ.

### Insight 22: Southern Origin Volume Dominance
- **Metric**: The South region dominates originations with **$143.30M funded** (12,651 loans, 13.79% default rate).
- **Analysis**: The South is the engine of the bank's volume. Underwriting standards here must be closely monitored, as even a small increase in the default rate would significantly impact overall cash flows.

---

## 8. Loan Purpose Performance

### Insight 23: Small Business Loans are Critical Risk
- **Metric**: Small Business loans exhibit a default rate of **25.62%** ($24.12M funded).
- **Analysis**: 1 in 4 small business loans defaults. Business loans carry much higher risk than consumer loans because business cash flows are highly volatile. Credit criteria for small businesses need immediate reform.

### Insight 24: Debt Consolidation Volume Concentration
- **Metric**: Debt Consolidation accounts for **47.21%** of all loans (18,214 loans) and **$232.46M in funding**.
- **Analysis**: With nearly half of the portfolio concentrated in a single purpose, the bank is highly exposed to consumer refinancing risk. The default rate for this segment is **14.55%**, showing that consolidating debt does not always fix borrower budget issues.

### Insight 25: Low-Risk Discretionary Categories (Weddings and Cars)
- **Metric**: Wedding loans default at **9.27%** ($9.23M funded); Car loans default at **10.35%** ($10.22M funded).
- **Analysis**: Borrowers prioritize repaying auto loans (which are secured by a utility asset) and wedding loans (which are linked to social capital and family support). These represent low-risk opportunities for portfolio diversification.

---

## Strategic Underwriting Recommendations
1. **Term Limit Caps**: Limit 60-month terms to borrowers with Grade A or B credit ratings.
2. **DTI Limits for Renters**: Cap maximum DTI at 20% for borrowers who rent.
3. **Small Business Exposure Cut**: Reduce originations in the Small Business category by 50% or enforce collateral requirements.
4. **West Region Adjustments**: Increase interest rate margins by 50-75 bps in the West region to price in the higher risk.
