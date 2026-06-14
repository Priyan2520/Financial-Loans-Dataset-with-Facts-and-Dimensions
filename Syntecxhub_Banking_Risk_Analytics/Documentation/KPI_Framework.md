# Banking KPIs & Metrics Framework

**Project**: Syntecxhub Banking Risk Analytics  
**Author**: Priya Pradeep Nakate  
**Role**: Senior Data Analyst & Banking Domain Expert  
**Date**: 2026-06-11  

---

## 1. Overview of Portfolio Metric Classifications
To evaluate the health of our lending business, metrics are classified into three core performance categories:
1. **Origination & Volume Metrics**: Measure the scale of business growth and capital dispersion.
2. **Pricing & Yield Metrics**: Evaluate the revenue-generating capacity of interest rates.
3. **Credit Risk & Default Metrics**: Monitor loan losses, delinquencies, and recovery performance.

---

## 2. KPI Definitions & Formulas

### 2.1 Total Applications
- **Definition**: The total number of loans approved, processed, and disbursed during the specified time period.
- **SQL Formula**: `COUNT(fact_loan_id)`
- **DAX Formula**: `Total Applications = COUNT(fact_loan[fact_loan_id])`
- **Business Purpose**: Tracks transaction growth and loan demand.

### 2.2 Total Funded Amount
- **Definition**: The total principal value disbursed to borrowers at origination.
- **SQL Formula**: `SUM(loan_amount)`
- **DAX Formula**: `Total Funded Amount = SUM(fact_loan[loan_amount])`
- **Business Purpose**: Tracks capital deployment and asset size.

### 2.3 Total Amount Received
- **Definition**: The total cash payments collected from borrowers, including principal repayments, interest payments, and late fees.
- **SQL Formula**: `SUM(total_payment)`
- **DAX Formula**: `Total Amount Received = SUM(fact_loan[total_payment])`
- **Business Purpose**: Tracks cash inflows, liquidity, and overall collections efficiency.

### 2.4 Average Interest Rate
- **Definition**: The weighted or simple average interest rate charged to borrowers.
- **SQL Formula**: `AVG(int_rate)`
- **DAX Formula**: `Average Interest Rate = AVERAGE(fact_loan[int_rate])`
- **Business Purpose**: Evaluates pricing yield. Used to determine if the interest rate covers default risk.

### 2.5 Average DTI (Debt-to-Income)
- **Definition**: The average percentage of a borrower's monthly gross income consumed by their monthly debt obligations.
- **SQL Formula**: `AVG(dti)`
- **DAX Formula**: `Average DTI = AVERAGE(fact_loan[dti])`
- **Business Purpose**: A key indicator of borrower leverage. High average DTIs correlate with increased default probabilities.

### 2.6 Good Loan Rate (Good Loan %)
- **Definition**: The percentage of the loan book that is either active and paying on time (`Current`) or has been completely repaid (`Fully Paid`).
- **SQL Formula**: `COUNT(CASE WHEN loan_status IN ('Fully Paid', 'Current') THEN 1 END) * 100.0 / COUNT(*)`
- **DAX Formula**: `Good Loan % = DIVIDE(CALCULATE([Total Applications], dim_loan_details[loan_status] IN {"Fully Paid", "Current"}), [Total Applications], 0)`
- **Business Purpose**: Represents the healthy, interest-yielding portion of our asset base.

### 2.7 Bad Loan Rate (Bad Loan % / Default Rate)
- **Definition**: The percentage of loans that have defaulted and been written off (`Charged Off`).
- **SQL Formula**: `COUNT(CASE WHEN loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(*)`
- **DAX Formula**: `Bad Loan % = DIVIDE(CALCULATE([Total Applications], dim_loan_details[loan_status] = "Charged Off"), [Total Applications], 0)`
- **Business Purpose**: The primary indicator of credit loss. Underwriters use this metric to adjust credit standards.

### 2.8 Recovery Rate
- **Definition**: The percentage of principal write-offs successfully recovered through collections and asset liquidation.
- **SQL Formula**: `SUM(CASE WHEN loan_status = 'Charged Off' THEN total_payment ELSE 0 END) * 100.0 / SUM(CASE WHEN loan_status = 'Charged Off' THEN loan_amount ELSE 0 END)`
- **DAX Formula**:
  ```dax
  Bad Loan Recovery Rate = 
  VAR BadFunded = CALCULATE([Total Funded Amount], dim_loan_details[loan_status] = "Charged Off")
  VAR BadReceived = CALCULATE([Total Amount Received], dim_loan_details[loan_status] = "Charged Off")
  RETURN
      DIVIDE(BadReceived, BadFunded, 0)
  ```
- **Business Purpose**: Measures the efficiency of the bank's collections department. A high recovery rate helps offset credit losses.

### 2.9 Approval Rate
- **Definition**: The percentage of loan applications submitted that were approved and funded.
- **Formula (Conceptual)**: `Approved and Funded Loans / Total Submitted Applications * 100%`
- **Data Note**: In this Kaggle dataset, only approved and funded transactions are recorded. Therefore, the historical approval rate for this specific database is 100%. In a production environment, this is tracked using a separate database containing rejected applications.

### 2.10 Month-over-Month (MoM) Growth
- **Definition**: The percentage change in loan originations or funded volumes compared to the previous month.
- **SQL Formula**:
  ```sql
  (current_month - previous_month) * 100.0 / NULLIF(previous_month, 0)
  ```
- **DAX Formula**:
  ```dax
  MoM Funded Growth = 
  VAR CurrentMonthFunded = [Total Funded Amount]
  VAR PrevMonthFunded = CALCULATE([Total Funded Amount], DATEADD(dim_date[datekey], -1, MONTH))
  RETURN
      DIVIDE(CurrentMonthFunded - PrevMonthFunded, PrevMonthFunded, 0)
  ```
- **Business Purpose**: Monitors short-term growth trends and origination velocity.

### 2.11 Year-over-Year (YoY) Growth
- **Definition**: The percentage change in performance metrics compared to the same month/quarter in the prior calendar year.
- **SQL Formula**:
  ```sql
  (current_year_value - previous_year_value) * 100.0 / NULLIF(previous_year_value, 0)
  ```
- **DAX Formula**:
  ```dax
  YoY Apps Growth = 
  VAR CurrentYearApps = [Total Applications]
  VAR PrevYearApps = CALCULATE([Total Applications], SAMEPERIODLASTYEAR(dim_date[datekey]))
  RETURN
      DIVIDE(CurrentYearApps - PrevYearApps, PrevYearApps, 0)
  ```
- **Business Purpose**: Isolates long-term growth trends by removing seasonal fluctuations (e.g., higher loan demand in December).
