# Power BI Dashboard Developer Guide & Design Specifications

This guide details the design architecture, visual standards, custom DAX formulas, and interactive controls implemented in the **Banking Risk Analytics & Loan Portfolio Intelligence Platform**. This dashboard is engineered for credit risk committees, retail lending underwriters, and financial analytics managers to monitor credit exposure, optimize pricing, and adjust underwriting limits.

---

## 1. Visual Identity & Design System

To ensure an enterprise-grade, premium user experience, the dashboard uses a **Modern Slate Dark Mode** design system. Dark themes improve visual hierarchy, highlight high-contrast indicators, and provide a sophisticated look suitable for executive presentations.

### 1.1 Color Palette & Theme Tokens

All dashboard components are styled using the following hex colors to maintain consistency:

| Design Token | Hex Code | Visual Application | Business Meaning |
| :--- | :--- | :--- | :--- |
| **Canvas Background** | `#0F172A` | Slate 900. Screen background. | Clean, modern backdrop. |
| **Container Card** | `#1E293B` | Slate 800. Card backgrounds. | Visual separation of panels. |
| **Active / Healthy Asset** | `#0D9488` | Teal 600. Positive KPI values, charts. | Low-risk credit segments. |
| **Defaulted Asset / Warning** | `#E11D48` | Rose 600. High-risk indicators, default rates. | Risk concentration areas. |
| **Muted Alert / Neutral** | `#EAB308` | Amber 500. Average yields, growth percentages. | Cautionary indicators. |
| **Primary Text** | `#F8FAFC` | Slate 50. Bold metrics and header labels. | High readability. |
| **Secondary Text** | `#94A3B8` | Slate 400. Slices, subtitles, axis labels. | Information hierarchy. |

### 1.2 Layout & Grid Rules
* **Aspect Ratio**: 16:9 widescreen format (1280px x 720px custom canvas).
* **Typography**: Primary typeface is **Segoe UI Semibold** (for headers and metrics) and **Segoe UI** (for axis labels and text blocks).
* **Card Design**: Rounded card borders with a `4px` corner radius, thin charcoal grey borders (`#334155`), and uniform `12px` inner padding.
* **Canvas Grid**: Consistent spacing between visual cards to ensure proper whitespace and layout balance.

---

## 2. Page-by-Page Specifications

The dashboard contains 5 conformed reporting tabs, each designed to answer specific business questions and support credit policy decisions.

### 2.1 Page 1: Executive Overview
* **Objective**: Provide the executive risk committee with a high-level view of retail lending performance, loan originations growth, and cash collections.
* **KPI Metrics**:
  * Total Applications (Count of loan IDs)
  * Total Capital Funded (Sum of principal disbursed)
  * Total Amount Collected (Sum of principal and interest received)
  * Portfolio Average Interest Rate (%)
  * Portfolio Average Debt-to-Income (DTI) (%)
* **Visual Layout**:
  * **Top Row**: 5 KPI Cards showing core metrics.
  * **Left Side**: Line and Clustered Column Chart showing *Monthly Originations Count* (bars) and *Capital Disbursed* (line) over time.
  * **Right Side**: Donut Chart showing the split of *Good Loans* vs. *Bad Loans* by volume.
  * **Bottom**: Filter bar containing Year, Quarter, and Loan Term slicers.
* **Decisions Supported**: Strategic capital allocation and monitoring overall growth trends.
* **Visual Reference**: [01_Executive_Overview.png](screenshots/01_Executive_Overview.png)

### 2.2 Page 2: Loan Portfolio Analysis
* **Objective**: Drill down into the specific terms and underwriting risk grades of the active loan book.
* **KPI Metrics**:
  * 36-Month Term Capital Allocation vs. 60-Month Term Allocation.
  * Average Funded Loan Amount.
* **Visual Layout**:
  * **Left Area**: Horizontal Bar Chart displaying *Funded Volume* by *Credit Grade* (A through G).
  * **Middle Area**: Clustered Column Chart comparing *Avg Interest Rate* and *Default Rate* by *Credit Grade* to identify pricing mismatches.
  * **Right Area**: Treemap showing *Funded Volume* across borrower *Income Categories* (Low, Medium, High).
* **Decisions Supported**: Grade-level risk assessments and adjusting interest rate margins for higher risk tiers.
* **Visual Reference**: [02_Portfolio_Analysis.png](screenshots/02_Portfolio_Analysis.png)

### 2.3 Page 3: Borrower Risk Profile
* **Objective**: Profile demographic characteristics (housing, job tenure, income) to identify high-default customer segments.
* **KPI Metrics**:
  * Tenant Default Rate (Renters)
  * Homeowner Default Rate (Mortgagors vs. outright owners)
* **Visual Layout**:
  * **Top Visual**: Grid Table displaying *Home Ownership Status*, *Average Income*, *Average Loan Amount*, *Default Rate*, and *Bad Loan Recovery Rate*.
  * **Bottom Left**: Clustered Bar Chart of *Employment Length* vs. *Default Rate* (analyzing if tenure correlates with repayment success).
  * **Bottom Right**: Scatter Plot of *Borrower Income* (X-axis) vs. *Default Rate* (Y-axis), with bubble sizes representing *Funded Amount* and colors representing *Credit Grade*.
* **Decisions Supported**: Adjusting credit score requirements and limits for specific employment and housing profiles.
* **Visual Reference**: [03_Borrower_Risk.png](screenshots/03_Borrower_Risk.png)

### 2.4 Page 4: KPI & Growth Monitoring
* **Objective**: Track business expansion and credit risk changes over time using time-intelligence metrics.
* **KPI Metrics**:
  * Month-over-Month (MoM) Application Growth (%)
  * Month-over-Month (MoM) Funded Volume Growth (%)
  * Month-over-Month (MoM) Collections Growth (%)
* **Visual Layout**:
  * **Top Row**: Time-intelligence KPI cards displaying current month figures alongside indicator icons comparing performance to the previous month.
  * **Middle Area**: Line Chart showing the cumulative *Year-to-Date (YTD) Funded Amount* vs. the *Previous Year YTD Funded Amount* to track seasonal performance.
  * **Bottom Area**: Matrix grid of Months vs. Years displaying absolute originations growth.
* **Decisions Supported**: Seasonal marketing adjustments and business growth forecasting.
* **Visual Reference**: [04_KPI_Monitoring.png](screenshots/04_KPI_Monitoring.png)

### 2.5 Page 5: Risk Segmentation & Geography
* **Objective**: Isolate geographic risk and identify debt-to-income (DTI) risk concentrations.
* **KPI Metrics**:
  * West Region Default Rate (%)
  * Northeast Region Default Rate (%)
* **Visual Layout**:
  * **Left Side**: Filled US Map visual displaying *Total Funded Amount* by State, with a color scale from light slate (low volume) to deep teal (high volume), and rose circles indicating *Default Rate*.
  * **Right Top**: Clustered Bar Chart of Top 10 States ranked by *Default Rate* (minimum 100 loans).
  * **Right Bottom**: Matrix displaying *DTI Buckets* (Rows) vs. *Loan Grades* (Columns), highlighting cell values using conditional formatting to show where high-default segments overlap.
* **Decisions Supported**: Regional credit exposure limits and setting state-specific DTI caps.
* **Visual Reference**: [05_Geographic_Risk.png](screenshots/05_Geographic_Risk.png)

---

## 3. Data Model & Relationships

The Power BI data model is structured as a **Star Schema** to optimize visual performance and simplify DAX queries.

```text
       dim_customer [1] ────┐
                            │
     dim_employment [1] ────┼─── (1:1 / 1:N Join) 
                            │
  dim_loan_details  [M] ────┼─── fact_loan [Fact] ───[M] dim_geography [1]
         │                  │
         ├── dim_loan_grade │
         └── dim_loan_purp  └─── [M] dim_date [1] (Active / Inactive Joins)
```

### 3.1 Date Relationships & Role-Playing Dimensions
The conformed date table (`dim_date`) connects to the central fact table (`fact_loan`) through 4 separate date columns:
1. `issue_date_id` ──> `dim_date[datekey]` (**Active Relationship**: Used for all standard chronological reporting).
2. `last_payment_date_id` ──> `dim_date[datekey]` (**Inactive Relationship**: Activated via DAX for collection analysis).
3. `next_payment_date_id` ──> `dim_date[datekey]` (**Inactive Relationship**).
4. `last_credit_pull_date_id` ──> `dim_date[datekey]` (**Inactive Relationship**).

---

## 4. DAX Measures Dictionary

Below is the complete set of DAX calculations implemented in the Power BI dashboard:

### 4.1 Volume & Origination Measures

#### Total Applications
Counts the total number of loan originations:
```dax
Total Applications = COUNT(fact_loan[fact_loan_id])
```

#### Total Funded Amount
Calculates the total capital disbursed to borrowers:
```dax
Total Funded Amount = SUM(fact_loan[loan_amount])
```

#### Total Amount Received
Calculates total cash collections (principal and interest):
```dax
Total Amount Received = SUM(fact_loan[total_payment])
```

#### Average Interest Rate
Calculates the average contract interest rate across selected loans:
```dax
Average Interest Rate = AVERAGE(fact_loan[int_rate])
```

#### Average DTI
Calculates the average Debt-to-Income ratio of selected borrowers:
```dax
Average DTI = AVERAGE(fact_loan[dti])
```

### 4.2 Quality & Recovery Measures

#### Good Loan Applications
Counts loans that are currently active or fully paid:
```dax
Good Loan Applications = 
CALCULATE(
    [Total Applications],
    dim_loan_details[loan_status] IN {"Fully Paid", "Current"}
)
```

#### Good Loan %
Calculates the percentage of healthy loans in the portfolio:
```dax
Good Loan % = DIVIDE([Good Loan Applications], [Total Applications], 0)
```

#### Bad Loan Applications (Defaults)
Counts loans that have defaulted (Charged Off):
```dax
Bad Loan Applications = 
CALCULATE(
    [Total Applications],
    dim_loan_details[loan_status] = "Charged Off"
)
```

#### Bad Loan % (Default Rate)
Calculates the portfolio default rate:
```dax
Bad Loan % = DIVIDE([Bad Loan Applications], [Total Applications], 0)
```

#### Bad Loan Recovery Rate
Measures cash recovery efficiency from defaulted (Charged Off) accounts:
```dax
Bad Loan Recovery Rate = 
VAR ChargedOffFunded = CALCULATE([Total Funded Amount], dim_loan_details[loan_status] = "Charged Off")
VAR ChargedOffReceived = CALCULATE([Total Amount Received], dim_loan_details[loan_status] = "Charged Off")
RETURN
    DIVIDE(ChargedOffReceived, ChargedOffFunded, 0)
```

### 4.3 Time Intelligence & Growth Measures

#### Month-over-Month (MoM) Applications Growth
Calculates the percentage change in application volume compared to the previous month:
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

#### Year-to-Date (YTD) Funded Amount
Calculates cumulative capital funded since the start of the calendar year:
```dax
YTD Funded Amount = TOTALYTD([Total Funded Amount], dim_date[datekey])
```

#### Month-over-Month (MoM) Collections Growth
Calculates the percentage change in repayments compared to the previous month:
```dax
MoM Collections Growth = 
VAR CurrentMonthCollections = [Total Amount Received]
VAR PrevMonthCollections = 
    CALCULATE(
        [Total Amount Received],
        DATEADD(dim_date[datekey], -1, MONTH)
    )
RETURN
    DIVIDE(CurrentMonthCollections - PrevMonthCollections, PrevMonthCollections, 0)
```

### 4.4 Role-Playing Inactive Relationship Measures

#### Payments by Collection Date
To report on cash collections based on when payments were received rather than when the loans were originated:
```dax
Payments by Collection Date = 
CALCULATE(
    [Total Amount Received],
    USERELATIONSHIP(fact_loan[last_payment_date_id], dim_date[datekey])
)
```

---

## 5. Performance Tuning & Best Practices

To ensure fast load times and smooth dashboard interactions, the data model has been optimized using the following guidelines:
1. **Star Schema Design**: Replaced the flat transactional table with conformed dimension tables, reducing memory usage and optimizing join paths.
2. **Aggregations and Data Types**: Converted text keys to integer IDs where possible and standardized numeric fields to fixed decimal values.
3. **No Auto Date/Time**: Disabled the "Auto Date/Time" setting in Power BI Desktop. This prevents Power BI from generating hidden date tables for every date column, reducing file size and memory footprint.
4. **Calculated Columns vs. Measures**: Created all logical classifications (like `income_category` and state `regions`) upstream in Python, reserving DAX for dynamic measures. This keeps data refreshes fast and dashboard cards responsive.
