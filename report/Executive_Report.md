# Executive Report: Loan Portfolio Risk & Yield Optimization

**Date**: 15 June 2026  
**To**: Chief Risk Officer & Executive Credit Risk Committee  
**From**: Priya Pradeep Nakate, Data Analytics Intern  
**Subject**: Portfolio Underwriting & Yield Mismatch Analysis  

---

## 1. Executive Summary

This report provides a formal evaluation of the bank's current consumer lending book containing **38,576 loans** with a total principal disbursement of **$435.76 million**. 

Overall, the portfolio is profitable, collecting **$473.07 million** in repayments (a gross cash surplus of **$37.31 million** representing a **8.56% net cash yield**). However, the portfolio carries a **13.82% default rate** (5,333 charged-off accounts). 

While a portion of defaults is expected, data analysis reveals several segments where interest rate pricing is insufficient to cover default risk. Implementing the targeted underwriting limits and rate adjustments detailed in this report is projected to protect interest margins and improve credit performance.

---

## 2. Portfolio Summary Metrics

Below is a consolidated summary of the active lending portfolio:

| Metric | Portfolio Value | Business Definition |
| :--- | :--- | :--- |
| **Total Loan Volume** | 38,576 | Count of unique originated loan contracts |
| **Total Disbursed Capital** | $435,757,075.00 | Total principal funded to borrowers |
| **Total Cash Collected** | $473,070,933.00 | Total principal + interest recovered |
| **Weighted Average Interest Rate** | 12.05% | Average contractual cost of debt charged |
| **Weighted Average DTI** | 13.33% | Average borrower debt service ratio |
| **Good Loan Ratio** | 86.18% | Active + fully paid loans by count (33,243) |
| **Bad Loan Ratio (Default Rate)** | 13.82% | Charged-off (defaulted) loans by count (5,333) |
| **Default Capital Exposure** | $57,219,820.00 | Disbursed principal tied to defaulted accounts |
| **Bad Loan Recovery Rate** | 56.90% | Collections department recovery rate on defaults |

---

## 3. Key Findings

Our data analysis reveals three structural risk concentrations:

### 3.1 Term Pricing Mismatch (36-Month vs. 60-Month Terms)
Loans with a **60-month term** default at a rate of **22.34%**, more than double the rate of **10.71%** for 36-month terms. This reflects a **116.05% relative risk increase**. 
However, our interest rate pricing model charges only **3.80% more** for 60-month terms (14.83% vs. 11.03%). This pricing is insufficient to offset the doubled default risk.

### 3.2 Grade G Net Loss Profile
Our underwriting sorting is accurate, with defaults scaling from **5.70% (Grade A)** up to **31.31% (Grade G)**. 
However, we charge Grade G borrowers an average interest rate of only **21.40%**. Because the Grade G default rate (31.31%) exceeds the interest rate (21.40%), this credit segment operates at a net capital loss.

### 3.3 Small Business Portfolio Risk
Small business loans exhibit a **25.62% default rate** ($24.12M funded). Cash-flow volatility in early-stage businesses makes this the highest-risk loan purpose in our portfolio.

### 3.4 Debt-to-Income (DTI) Tipping Point
Default rates rise steadily as borrower leverage increases, but we identify a critical tipping point at the **10% DTI mark**. Beyond 10% DTI, default rates jump by **176 basis points**, signaling an underwriting threshold.

---

## 4. Strategic Recommendations

To improve portfolio quality and protect net interest margins, we recommend that the credit committee approve the following credit policy modifications:

```mermaid
graph TD
    A[Identify Portfolio Risk Clusters] --> B(Adjust 60-Month Pricing)
    A --> C(Revise Grade G Rates)
    A --> D(Limit Tenant DTI at 20%)
    A --> E(Enforce Business Collateral)
    
    B --> F[Increase rates +250 bps for 60m terms]
    C --> G[Increase rates +300 bps for Grades F/G]
    D --> H[Mitigate Renter Defaults]
    E --> I[Require collateral on business loans >$10k]
```

1. **Adjust Term Pricing**: Increase interest rates on all 60-month loans by **250 basis points** and restrict long-term products to Grades A through C.
2. **Increase Grade F & G Pricing**: Elevate average interest rates on Grades F and G by **300 basis points** to cover default losses.
3. **Enforce Business Loan Collateral**: Require physical collateral or personal guarantees for all small business loans exceeding $10,000.
4. **Limit Tenant Debt Ratios**: Cap maximum DTI at **20%** for borrowers who rent.
5. **Geographic Targeting**: Shift originations marketing focus toward Northeast states (NY, NJ, PA) which carry our lowest risk (**12.71%** default rate) and highest relative returns.
