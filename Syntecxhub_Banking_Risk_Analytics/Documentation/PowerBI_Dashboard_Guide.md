# Power BI Dashboard Guide

This guide details the design, structure, and metrics of the interactive 6-page Power BI Dashboard built for credit risk managers, underwriters, and lending executives.

---

## 1. Dashboard Structure & User Intent

The dashboard is structured into specific tabs, each addressing a key area of portfolio health and supporting business decisions.

### 1.1 Page 1: Executive Overview
* **Business Purpose**: Gives senior leadership a quick view of originations and cash collections.
* **Key Visuals**:
  * **Summary Metrics**: Total originations, capital disbursed, repayments collected, average interest rate, and average DTI.
  * **Originations Trend Line**: Monthly originations and funding volumes.
  * **Good vs. Bad Loan Chart**: Proportions of active/fully paid loans vs. write-offs.
* **Decisions Supported**: Portfolio growth monitoring and capital allocation reviews.
* **Screenshot Caption**: `executive_overview.png` - *Portfolio Health Summary showing originations, repayments, interest rates, and loan status split.*

### 1.2 Page 2: Loan Portfolio Analysis
* **Business Purpose**: Drills down into the specific terms and grades of the active loan book.
* **Key Visuals**:
  * **Term Split**: Volume and performance comparison between 36-month and 60-month terms.
  * **Grade Grid**: Breakdown of loan counts and average interest rates by underwriting grades (A-G).
  * **Income Breakdown**: Loan distribution across low, medium, and high income tiers.
* **Decisions Supported**: Product term guidelines and rate pricing adjustments.
* **Screenshot Caption**: `loan_portfolio_analysis.png` - *Term and Grade Breakdown displaying loan distribution across 36/60 month contracts and underwriting grades.*

### 1.3 Page 3: Borrower Risk Analysis
* **Business Purpose**: Analyzes borrower characteristics to identify high-default demographics.
* **Key Visuals**:
  * **Home Ownership Grid**: Default rates grouped by housing status (RENT, MORTGAGE, OWN).
  * **Employment Tenure Chart**: Default rates based on borrower job length.
  * **Annual Income vs. Default**: Default rate trends across income segments.
* **Decisions Supported**: Adjusting underwriting criteria for specific borrower segments.
* **Screenshot Caption**: `borrower_risk_analysis.png` - *Borrower Demographics showing home ownership, job tenure, and income risks.*

### 1.4 Page 4: KPI Dashboard
* **Business Purpose**: Monitors performance changes over time using time-intelligence metrics.
* **Key Visuals**:
  * **Month-over-Month (MoM) Growth**: Percentage changes in originations and funded amounts.
  * **Year-over-Year (YoY) Growth**: Performance comparison against the same period last year.
  * **Year-to-Date (YTD) Trends**: Cumulative originations over the current calendar year.
* **Decisions Supported**: Growth forecasting and seasonal volume tracking.
* **Screenshot Caption**: `kpi_dashboard.png` - *Time-Intelligence Report tracking Month-over-Month and Year-over-Year volume fluctuations.*

### 1.5 Page 5: Risk Segmentation Dashboard
* **Business Purpose**: Isolates risk clusters across multiple variables (DTI, state, grade).
* **Key Visuals**:
  * **DTI Bucket Risk Grid**: Default rates grouped by debt-to-income buckets (0-5%, 5-10%, etc.).
  * **US Geographic Heat Map**: States shaded by originations; color bubbles highlighting default rates.
  * **Concentration Analysis Grid**: Spots overlapping risk (e.g., renters in the West region with 60-month terms).
* **Decisions Supported**: Regional credit limits and DTI thresholds.
* **Screenshot Caption**: `risk_segmentation_dashboard.png` - *Geographic and Credit Risk Heat Map identifying regional default hotspots and debt-to-income limits.*


---

## 2. KPI Formulas & DAX Calculations

The dashboard relies on a core set of measures. To keep performance fast, all calculations are built as DAX measures in Power BI.

### 2.1 Core Portfolio Metrics

#### Total Applications
Counts the number of originations.
```dax
Total Applications = COUNT(fact_loan[fact_loan_id])
```

#### Total Funded Amount
Calculates the total capital disbursed.
```dax
Total Funded Amount = SUM(fact_loan[loan_amount])
```

#### Total Amount Received
Tracks cash collections.
```dax
Total Amount Received = SUM(fact_loan[total_payment])
```

#### Average Interest Rate
```dax
Average Interest Rate = AVERAGE(fact_loan[int_rate])
```

#### Average DTI
```dax
Average DTI = AVERAGE(fact_loan[dti])
```

---

### 2.2 Credit Quality & Recovery Metrics

#### Good Loan Applications
```dax
Good Loan Applications = 
CALCULATE(
    [Total Applications],
    dim_loan_details[loan_status] IN {"Fully Paid", "Current"}
)
```

#### Good Loan %
```dax
Good Loan % = DIVIDE([Good Loan Applications], [Total Applications], 0)
```

#### Bad Loan Applications (Defaults)
```dax
Bad Loan Applications = 
CALCULATE(
    [Total Applications],
    dim_loan_details[loan_status] = "Charged Off"
)
```

#### Bad Loan % (Default Rate)
```dax
Bad Loan % = DIVIDE([Bad Loan Applications], [Total Applications], 0)
```

#### Bad Loan Recovery Rate
Measures collections efficiency on defaulted loans by comparing payments received against funded principal.
```dax
Bad Loan Recovery Rate = 
VAR BadFunded = CALCULATE([Total Funded Amount], dim_loan_details[loan_status] = "Charged Off")
VAR BadReceived = CALCULATE([Total Amount Received], dim_loan_details[loan_status] = "Charged Off")
RETURN
    DIVIDE(BadReceived, BadFunded, 0)
```

---

### 2.3 Time Intelligence & Growth Calculations

#### Month-over-Month (MoM) Originations Growth
Calculates growth compared to the previous month.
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

#### Year-to-Date (YTD) Capital Disbursed
```dax
YTD Funded Amount = TOTALYTD([Total Funded Amount], dim_date[datekey])
```

---

### 2.4 Handling Inactive Relationships in DAX
The date table (`dim_date`) connects to `fact_loan` through four separate date columns:
1. `issue_date_id` (Active relationship)
2. `last_payment_date_id` (Inactive relationship)
3. `next_payment_date_id` (Inactive relationship)
4. `last_credit_pull_date_id` (Inactive relationship)

By default, any visual grouped by date filters the portfolio by the **issue date** (origination). To check payments received based on the actual payment date rather than the loan's origination date, we activate the inactive relationship using `USERELATIONSHIP`:

```dax
Payments by Payment Date = 
CALCULATE(
    [Total Amount Received],
    USERELATIONSHIP(fact_loan[last_payment_date_id], dim_date[datekey])
)
```

---

## 3. User & Interaction Guide

### 3.1 Report Slicers
Every report page contains a sidebar panel with filters to help users slice the data:
* **Calendar Slicer**: Filter by Year, Quarter, or Month.
* **Grade Slicer**: Filter by macro credit grade (A to G).
* **Term Slicer**: Toggle between "36 months" and "60 months".
* **Employment Length Slicer**: Filter by borrower tenure.
* **Home Ownership Slicer**: Filter by RENT, MORTGAGE, or OWN.

### 3.2 Slicer Best Practices
* **Cross-Filtering**: Selecting a specific state on the Geographic page automatically filters the Borrower Profile and Executive Overview charts.
* **Reset Filters**: A "Clear All Filters" button is present at the top of the sidebar panel to reset the report state.
