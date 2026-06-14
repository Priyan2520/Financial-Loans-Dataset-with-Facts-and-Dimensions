# DAX Measures Reference Guide

**Project**: Syntecxhub Banking Risk Analytics  
**Platform**: Power BI Desktop / Service  
**Author**: Priya Pradeep Nakate  
**Role**: Power BI Architect & Senior Data Analyst  

---

## 1. Core Portfolio KPIs

### 1.1 Total Applications
Counts the total number of loans issued.
```dax
Total Applications = COUNT(fact_loan[fact_loan_id])
```
- **Business Purpose**: Tracks the volume of successful originations.

### 1.2 Total Funded Amount
Calculates the total principal value disbursed.
```dax
Total Funded Amount = SUM(fact_loan[loan_amount])
```
- **Business Purpose**: Measures portfolio capital deployment.

### 1.3 Total Amount Received
Sum of all repayments made by borrowers (principal + interest).
```dax
Total Amount Received = SUM(fact_loan[total_payment])
```
- **Business Purpose**: Monitors gross liquidity inflows.

### 1.4 Average Interest Rate
Calculates the average interest rate across the portfolio.
```dax
Average Interest Rate = AVERAGE(fact_loan[int_rate])
```
- **Business Purpose**: Evaluates portfolio pricing and yield.

### 1.5 Average DTI
Calculates the average Debt-to-Income ratio of borrowers.
```dax
Average DTI = AVERAGE(fact_loan[dti])
```
- **Business Purpose**: Monitors debt capacity and credit risk.

---

## 2. Good vs. Bad Loan Metrics

### 2.1 Good Loan Applications
```dax
Good Loan Applications = 
CALCULATE(
    [Total Applications],
    dim_loan_details[loan_status] IN {"Fully Paid", "Current"}
)
```

### 2.2 Good Loan %
```dax
Good Loan % = DIVIDE([Good Loan Applications], [Total Applications], 0)
```
- **Business Purpose**: Tracks the percentage of active/healthy loans.

### 2.3 Bad Loan Applications
```dax
Bad Loan Applications = 
CALCULATE(
    [Total Applications],
    dim_loan_details[loan_status] = "Charged Off"
)
```

### 2.4 Bad Loan %
```dax
Bad Loan % = DIVIDE([Bad Loan Applications], [Total Applications], 0)
```
- **Business Purpose**: The default rate of the portfolio.

### 2.5 Bad Loan Recovery Rate
```dax
Bad Loan Recovery Rate = 
VAR BadFunded = CALCULATE([Total Funded Amount], dim_loan_details[loan_status] = "Charged Off")
VAR BadReceived = CALCULATE([Total Amount Received], dim_loan_details[loan_status] = "Charged Off")
RETURN
    DIVIDE(BadReceived, BadFunded, 0)
```
- **Business Purpose**: Measures how much of the defaulted principal was successfully recovered through collections.

---

## 3. Time Intelligence & Growth Dynamics

### 3.1 Month-over-Month (MoM) Applications Growth
```dax
MoM Apps Growth = 
VAR CurrentMonthApps = [Total Applications]
VAR PrevMonthApps = 
    CALCULATE(
        [Total Applications],
        DATEADD(dim_date[datekey], -1, MONTH)
    )
RETURN
    DIVIDE(CurrentMonthApps - PrevMonthApps, PrevMonthApps, 0)
```

### 3.2 Month-over-Month (MoM) Funded Amount Growth
```dax
MoM Funded Growth = 
VAR CurrentMonthFunded = [Total Funded Amount]
VAR PrevMonthFunded = 
    CALCULATE(
        [Total Funded Amount],
        DATEADD(dim_date[datekey], -1, MONTH)
    )
RETURN
    DIVIDE(CurrentMonthFunded - PrevMonthFunded, PrevMonthFunded, 0)
```

### 3.3 Year-over-Year (YoY) Applications Growth
```dax
YoY Apps Growth = 
VAR CurrentYearApps = [Total Applications]
VAR PrevYearApps = 
    CALCULATE(
        [Total Applications],
        SAMEPERIODLASTYEAR(dim_date[datekey])
    )
RETURN
    DIVIDE(CurrentYearApps - PrevYearApps, PrevYearApps, 0)
```

### 3.4 YTD (Year-to-Date) Funded Amount
```dax
YTD Funded Amount = TOTALYTD([Total Funded Amount], dim_date[datekey])
```

---

## 4. Advanced Relationship Handling (Inactive Joins)

Because `dim_date` has multiple connections to `fact_loan` (issue date, payment date, credit pull date), we use inactive relationships and activate them explicitly in DAX to avoid loop joins.

### 4.1 Payments Received (Based on Payment Date)
```dax
Payments by Payment Date = 
CALCULATE(
    [Total Amount Received],
    USERELATIONSHIP(fact_loan[last_payment_date_id], dim_date[datekey])
)
```
- **Function Explanation**: `USERELATIONSHIP` temporarily activates the inactive join between the fact's payment date and the date table, overriding the default active issue date relationship.
