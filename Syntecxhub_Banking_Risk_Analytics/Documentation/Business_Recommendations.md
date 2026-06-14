# Credit Policy & Portfolio Strategy Recommendations

To: Lending Risk Committee, Senior Underwriting Team, and Executive Leadership  
From: Priya Pradeep Nakate, Data Analytics Intern  
Organization: Syntecxhub  
Internship Period: 15 May 2025 – 22 May 2025  


---

## 1. Credit Underwriting Policy Changes

The data shows clear boundaries where default risk increases significantly. Adjusting our credit policies at these key boundaries will help reduce write-offs while keeping loan volume healthy.

### 1.1 Establish Debt-to-Income (DTI) Hard Caps
Our analysis indicates that default rates increase by 176 basis points when a borrower's DTI ratio crosses the 10% mark.
* **Renter DTI Cap**: We recommend capping the maximum allowable DTI at 20% for all borrowers who rent their homes. Renters default at a rate of 14.57% and generally have less financial cushion than homeowners.
* **Mortgagor DTI Rules**: Allow DTI ratios up to 25% for borrowers with mortgages, provided their annual income exceeds $80,000.

### 1.2 Tighten Rules for 60-Month Term Loans
Borrowers on 60-month terms default at 22.34%—more than double the rate of 36-month borrowers (10.71%). 
* **Grade Restrictions**: Limit 60-month loan terms to applicants rated Grade A or B. 
* **Exclude Low-Grade Borrowers**: Stop offering 60-month terms to borrowers rated Grade D through G. These long-term, low-grade loans represent our highest risk concentration.

### 1.3 Require Collateral for Small Business Loans
Small business loans have a default rate of 25.62%. One in four business owners defaults, making this our most volatile segment.
* **Collateral Rules**: Require physical collateral or personal guarantees for all business-purpose loans exceeding $10,000.
* **Alternative Criteria**: For unsecured business loans under $10,000, require a minimum credit score of 720 and at least two years of business operating history.

---

## 2. Interest Rate Pricing Adjustments

Our current interest rates do not fully cover the risk of default in our lowest-grade and longest-term segments. We need to adjust our pricing to remain profitable.

### 2.1 Adjust Interest Rates for 60-Month Loans
* **The Issue**: We currently charge an average interest rate of 14.83% for 60-month terms, which is only 3.8% higher than our 36-month rate (11.03%). This interest premium does not cover the 11.6% increase in default rate.
* **The Action**: Increase the base interest rate for all 60-month loans by **250 basis points**. This adjustment will align our pricing with the longer risk exposure.

### 2.2 Increase Rates for Grades F and G
* **The Issue**: Grade G loans carry a 31.31% default rate, but we charge an average interest rate of only 21.40%. Even after collections recoveries, this segment operates at a net loss.
* **The Action**: Increase interest rates for Grades F and G by **300 basis points** to ensure these high-risk loans cover their defaults. If regulatory interest caps prevent this increase, we should stop writing loans in these segments.

---

## 3. Geographic Concentration and Underwriting Limits

Our default rates are unevenly distributed across the United States. We should adjust our lending limits based on regional performance.

```mermaid
graph TD
    A[Portfolio Capital Allocation] --> B[West Region: 15.12% Default]
    A --> C[Northeast Region: 12.71% Default]
    A --> D[South Region: 13.79% Default]
    
    B --> B1[Action: Increase Rate Margins by +75 bps]
    C --> C1[Action: Launch Target Marketing Campaigns]
    D --> D1[Action: Tighten Income Verification]
```

### 3.1 Adjust Terms in the West Region
* **The Issue**: The West region (specifically California and Nevada) has our highest regional default rate at 15.12%, while holding $125M of our active capital.
* **The Action**: Increase interest rate margins in the West region by **50 to 75 basis points** to cover the higher default rates.

### 3.2 Expand Lending in the Northeast
* **The Issue**: The Northeast has our lowest regional default rate at 12.71% ($107.4M funded).
* **The Action**: Increase marketing efforts in New York, Pennsylvania, and New Jersey. This region offers our best risk-adjusted returns.

### 3.3 Enforce Strict Income Verification in the South
* **The Issue**: The South region dominates our originations with $143.30M funded, but has a moderate default rate of 13.79%.
* **The Action**: Require full income verification (tax returns or pay stubs) for all Southern applicants seeking loans over $15,000 to prevent fraud and reduce defaults.

---

## 4. Dashboard Monitoring & Report Governance

To ensure the executive and risk teams get maximum value from our Power BI reporting suite, we recommend the following governance guidelines:

* **Update Schedule**: Schedule a daily data refresh for the dashboard, timed to complete before 8:00 AM. This ensures credit officers start each day with accurate portfolio metrics.
* **Monthly Risk Review**: Use the *Borrower Risk Profile* and *Geographic Segmentation* pages during monthly risk committee meetings to identify emerging credit issues.
* **Role-Based Access**: Restrict access to the processed tables and the dashboard to authorized credit, risk, and underwriting teams. Sensitive borrower data should remain masked.
* **Ad-Hoc SQL Queries**: For custom queries or one-off reports, reference the conformed views documented in our *SQL Analysis Guide* to ensure consistent KPI definitions.
