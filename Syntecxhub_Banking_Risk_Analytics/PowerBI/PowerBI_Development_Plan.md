# Power BI Development Plan & Dashboard Layout Design

**Project**: Syntecxhub Banking Risk Analytics  
**Author**: Priya Pradeep Nakate  
**Role**: Power BI Architect & Senior BI Consultant  

---

## 1. Visual Identity & Styling Guide
To deliver a premium, executive-grade product, the dashboard uses a **Modern Dark Mode** layout with vibrant accent colors. This prevents a "standard student project" look and feels like an enterprise software solution.

### Color Palette (Hex Codes)
- **Primary Background**: `#0F172A` (Slate 900 - Dark, sleek screen canvas)
- **Container / Card Background**: `#1E293B` (Slate 800 - Glassmorphism card container)
- **Good Loans / Positive Yield**: `#0D9488` (Teal 600 - High contrast, positive indicator)
- **Bad Loans / Default Risk**: `#E11D48` (Rose 600 - High contrast, warning indicator)
- **KPI Highlight / Neutral Metric**: `#EAB308` (Gold/Amber 500 - Sophisticated tone for averages)
- **Text (Primary)**: `#F8FAFC` (Slate 50 - Off-white, crisp legibility)
- **Text (Muted)**: `#94A3B8` (Slate 400 - Gray for labels and details)

### Typography & Grid Layout
- **Font Family**: `Segoe UI Semibold` (Headers), `Segoe UI` (Labels/Values) - Web-safe and native to Power BI.
- **Card Styling**: 4px border radius, subtle dark grey borders (`#334155`), and inner padding to maintain breathing room.
- **Grid Structure**: 16:9 widescreen canvas, using grid spacing to align all card elements.

---

## 2. Page-by-Page Layout Specifications

### Page 1: Executive Summary (Portfolio Overview)
- **Objective**: Provide a high-level view of originations, funding, repayments, and pricing yields.
- **Top Row (KPI Cards)**:
  - Card 1: `Total Applications` (Formatted value, e.g. "38.6K")
  - Card 2: `Total Funded Amount` (Formatted, e.g. "$435.7M")
  - Card 3: `Total Amount Received` (Formatted, e.g. "$473.0M")
  - Card 4: `Average Interest Rate` (Percentage, e.g. "12.05%")
  - Card 5: `Average DTI` (Percentage, e.g. "13.33%")
- **Main Section (Visuals)**:
  - **Left Area**: Line Chart showing `Total Applications` and `Total Funded Amount` by month (X-axis: Month Name/Year, Y-axis: Count & Sum) to track growth trends.
  - **Right Area**: Horizontal Bar Chart displaying `Loan Count` and `Funded Amount` by `Loan Status` ("Fully Paid", "Current", "Charged Off") for status breakdown.
  - **Bottom Filter Strip**: Slicers for `Year`, `Quarter`, and `Term`.

---

### Page 2: Good vs. Bad Loan Analysis
- **Objective**: Deep-dive into portfolio credit quality, highlighting defaults and recovery rates.
- **Top Row (KPI Cards)**:
  - Card 1: `Good Loan Percentage` (Teal accent, e.g. "86.18%")
  - Card 2: `Bad Loan Percentage` (Rose accent, e.g. "13.82%")
  - Card 3: `Bad Loan Recovery Rate` (Gold accent, e.g. "108.6%")
- **Main Section (Visuals)**:
  - **Left Visual**: Two Donut Charts:
    - Donut 1: Good vs. Bad Loans by Count (showing Teal for Good, Rose for Bad).
    - Donut 2: Good vs. Bad Loans by Funded Value.
  - **Middle Visual**: Area Chart showing Cumulative Repayments vs. Funded Amounts over time for Good Loans vs. Bad Loans.
  - **Right Visual**: Pivot Matrix showing `Grade` (Rows) vs. `Loan Status` (Columns) with cell color conditional formatting (heatmap style) for concentration identification.

---

### Page 3: Customer Segmentation
- **Objective**: Evaluate how borrower demographics (income, home ownership, job) impact repayment performance.
- **Main Section (Visuals)**:
  - **Top Left**: Vertical Bar Chart showing `Total Applications` and `Default Rate` by `Income Group` (Low, Medium, High).
  - **Top Right**: Tree Map displaying `Total Funded Amount` by `Home Ownership` (MORTGAGE, RENT, OWN).
  - **Bottom Left**: Clustered Column Chart for `Employment Length` (X-axis) vs. `Default Rate` (Y-axis) to see if tenure impacts credit risk.
  - **Bottom Right**: Table displaying top 20 `Employment Titles` by volume, listing average income, average loan amount, and default rate.
- **Interactivity**: Slicers for `Verification Status` and `Application Type`.

---

### Page 4: Risk Analytics
- **Objective**: Expose correlations between underwriting criteria (DTI, Interest Rates, Grades) and financial loss.
- **Main Section (Visuals)**:
  - **Top Visual**: Stacked Column Chart showing `Grade` and `Sub-Grade` along the X-axis and `Default Rate` as a line overlay.
  - **Middle Visual**: Scatter Plot:
    - X-axis: `Average Interest Rate`
    - Y-axis: `Average DTI`
    - Bubble Size: `Total Funded Amount`
    - Bubble Color: `Grade` (A-G)
    - *Purpose*: Shows how pricing risk (interest rate) matches borrower leverage (DTI).
  - **Bottom Visual**: Heatmap Matrix: DTI Buckets (Rows) vs. Interest Rate Tiers (Columns), showing average default rates.

---

### Page 5: Geographic Analysis
- **Objective**: Reveal geographic concentration of risk and capital dispersion.
- **Main Section (Visuals)**:
  - **Left Visual**: Filled US Map, colored by `Total Funded Amount` (gradient from light slate to deep teal). This immediately shows where the loan book is concentrated.
  - **Right Top**: Bar Chart showing Top 10 States by `Default Rate` (filtering for states with at least 100 applications).
  - **Right Bottom**: Clustered Column Chart comparing Regional Metrics (Northeast, Midwest, South, West) across `Total Funded Amount` and `Default Rate`.

---

### Page 6: Executive Recommendations
- **Objective**: Present data findings in a structured, actionable dashboard sheet.
- **Main Section (Visuals)**:
  - **Left Text Area**: Integrated narrative card presenting the 5 key business findings (e.g., Grade D/E high loss, Renters risk).
  - **Right Column**: Direct action items for underwriters (e.g., cap DTI at 20% for renters, reduce limits on Grade D/E).
  - **Key Interactive Element**: Dynamic Card displaying "Selected State Default Rate" which updates as the user clicks different states on a mini US map slicer, showing localized risk.
