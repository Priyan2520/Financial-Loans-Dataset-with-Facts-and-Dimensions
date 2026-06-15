# Banking Risk Analytics & Loan Portfolio Intelligence Platform
### SQL | Python | Power BI | Data Warehousing | Credit Risk Analytics

Developed by **Priya Pradeep Nakate**  
**Role**: Data Analytics Intern | **SyntecxHub**  
**Internship Period**: 15 May 2025 – 15 June 2025  
**Project Delivery Timeline**: Completed within 1 week as part of internship deliverables  

---

## 1. Executive Summary

Lending institutions generate interest income from loans, but they are exposed to **credit default risk**—the financial loss resulting from a borrower's failure to repay. Managing this risk requires balancing portfolio growth with underwriting quality.

This project transforms a flat transactional dataset of **38,576 consumer loans** representing **$435.76 million** in disbursements into a conformed **Star Schema data warehouse**. The data model is optimized for query speeds and reporting.

Using this structured data, we authored relational SQL query scripts and developed a **5-page interactive Power BI dashboard suite** in Modern Dark Mode. The analysis identified critical pricing mismatches—specifically on 60-month terms and Grade G write-offs—and borrower capacity constraints. We provided actionable credit policy recommendations to the CRO to improve portfolio profitability.

---

## 2. Project Highlights

- **38,000+ Loans Restructured**: Evolved raw transaction files into a conformed Star Schema (1 Fact table, 6 Dimension tables) using Python.
- **Automated Validation**: Integrated post-ETL tests verifying primary key uniqueness, foreign key relationships, role-playing date dimensions, and value boundaries.
- **SQL Relational Queries**: Authored SQL scripts utilizing table joins, window functions (`LAG()`), and Common Table Expressions (CTEs) to trace defaults, calculate Month-over-Month growth, and profile risk.
- **Interactive Dashboard Suite**: Designed a conformed 5-page reporting dashboard in Power BI displaying KPIs, trends, and regional risk maps.
- **Advanced DAX Formulas**: Formulated custom DAX calculations to calculate running metrics and handled role-playing date relationships using `USERELATIONSHIP`.
- **Pricing Yield Optimization**: Discovered that 60-month terms and Grade G write-offs were underpriced relative to default risk, proposing pricing adjustments.

---

## 3. Skills Demonstrated

| Technical Skills | Analytics Skills | Business Skills |
| :--- | :--- | :--- |
| Database Normalization | Credit Risk Segmentation | Interest Yield Optimization |
| Star Schema Data Modeling | Trend & Cohort Analysis | Underwriting Policy Design |
| Python ETL Pipeline Programming | Leverage & DTI Profiling | Risk-Adjusted Return Analysis |
| Advanced SQL Querying | Time Intelligence Reporting | Strategic Credit Guidelines |
| Power BI Desktop & DAX | Geographic Risk Mapping | Executive Performance Reporting |
| Git & GitHub Version Control | Imputation & Cleansing | Portfolio Exposure Limits |

---

## 4. Business Problem

Lending institutions must manage credit default risk to ensure profitability. Raw transactional data is often stored in flat files, containing missing fields, duplicate entries, and inconsistent formatting. 

Without a structured data model and automated pipeline, it is difficult to identify default concentrations, trace collections recovery rates, and verify if interest rates cover credit losses. This project cleans the raw transactions and builds a business intelligence system to support risk management and underwriting decisions.

---

## 5. Solution Architecture

The system uses a layered architecture, starting from raw CSV flat files, running through a Python cleaning script, normalizing into a conformed Star Schema, and loading into SQL queries and Power BI visuals.

```text
  Raw Data (CSVs) ──> Python ETL (clean_and_normalize.py) ──> Star Schema (data/processed/)
                                                                     │
    ┌────────────────────────────────────────────────────────────────┘
    ▼
  Database Ingestion (sql/) ──> SQL Queries ──> Power BI Model ──> DAX Measures ──> Interactive Dashboard
```
*For a detailed look at the ingestion and processing flow, see the [Technical Documentation](report/Technical_Documentation.md).*

---

## 6. Dataset Overview

The lending database consists of transactional records of **38,576 loans** originated between 2007 and 2011.

- **Loan Records**: Total principal disbursed of **$435.76 million**, with a weighted average interest rate of **12.05%** and average borrower DTI of **13.33%**.
- **Borrower Profiles**: Stated gross annual income, housing status (Rent, Mortgage, Own), job title, and employment length.
- **Lending Performance**: Tracks loan status (Fully Paid, Current, Charged Off), monthly installments, and total payments collected (**$473.07 million**).
- **Geographic Segmentation**: Borrower location by state code, grouped into regions (Northeast, Midwest, South, West).
- **Loan Status Splitting**: Portfolio contains **33,243 Good Loans** (86.18% good loan ratio) and **5,333 Bad Loans** (13.82% default rate) representing $57.22M in defaulted principal.

---

## 7. Portfolio Summary Metrics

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

## 8. Dashboard Previews (Modern Slate Dark Mode)

The Power BI reporting suite is designed in dark mode to improve visual hierarchy and highlight risk metrics.

### 8.1 Page 1: Executive Overview
*Provides a high-level view of originations, funded volume, cash collections, interest rates, and good vs. bad loan distributions.*

![Executive Overview](dashboard/screenshots/01_Executive_Overview.png)

### 8.2 Page 2: Loan Portfolio Analysis
*Drills down into product term distributions (36 vs 60 months), underwriting grades (A-G), and borrower income tiers.*

![Loan Portfolio Analysis](dashboard/screenshots/02_Portfolio_Analysis.png)

### 8.3 Page 3: Borrower Risk Profile
*Profiles demographic characteristics, home ownership risk grids, employment lengths, and income vs default rate correlations.*

![Borrower Risk Analysis](dashboard/screenshots/03_Borrower_Risk.png)

### 8.4 Page 4: KPI & Growth Monitoring
*Monitors business expansion and credit risk changes over time using custom DAX time-intelligence growth cards.*

![KPI Monitoring](dashboard/screenshots/04_KPI_Monitoring.png)

### 8.5 Page 5: Risk Segmentation & Geography
*Isolates regional credit risk concentrations and debt-to-income (DTI) tipping points on a map visual.*

![Geographic Risk](dashboard/screenshots/05_Geographic_Risk.png)

---

## 9. Key Risk Findings

1. **Underpriced Long-Term Loans**: 60-month term loans default at a rate of **22.34%**, more than double 36-month terms (**10.71%**), showing a **116.05% relative risk increase**. However, we only charge 3.8% more for 60-month terms (14.83% vs 11.03%). This pricing does not cover the risk.
2. **Grade G Deficit**: Grade G loans carry a **31.31% default rate** but are charged an average interest rate of only **21.40%**, operating at a net capital loss.
3. **Small Business Portfolio Risk**: Small business loans exhibit a **25.62% default rate** ($24.12M funded), reflecting cash-flow volatility in early-stage businesses.
4. **DTI Tipping Point**: Portfolio defaults jump by **176 basis points** when a borrower's DTI ratio crosses **10%**, signaling an underwriting threshold.
5. **Geographic Risk Concentrations**: The West region carries the highest default rate (**15.12%**), whereas the Northeast region represents our lowest-risk, most stable geographic area (**12.71%** default rate).

*For a detailed breakdown of all 25 specific findings, see the [Banking Insights Report](report/Banking_Insights_Report.md).*

---

## 10. Strategic Underwriting Recommendations

To improve portfolio quality and protect net interest margins, we recommend implementing the following policy changes:

1. **Adjust Term Pricing**: Increase interest rates on all new 60-month loans by **250 basis points** and restrict them to borrowers in Grades A through C.
2. **Increase Grade F & G Pricing**: Elevate average interest rates on Grades F and G by **300 basis points** to cover default losses.
3. **Enforce Business Loan Collateral**: Require physical collateral or personal guarantees for all small business loans exceeding $10,000.
4. **Limit Tenant Debt Ratios**: Cap maximum DTI at **20%** for borrowers who rent.
5. **Geographic Expansion**: Shift marketing focus toward Northeast states (NY, PA, NJ) to grow volume in low-risk, high-recovery territories.

*For complete credit policy guidelines, see the [Business Recommendations Report](report/Business_Recommendations.md).*

---

## 11. Project Repository Structure

The repository is organized according to enterprise standards:

```text
├── data/
│   ├── raw/                 # Original raw CSV files
│   └── processed/           # Processed, conformed dimensional tables
├── sql/                     # Database setup scripts and analytical queries
├── scripts/                 # Python data prep, ETL, and validation scripts
├── notebooks/               # Jupyter notebook conducting exploratory analytics
├── images/                  # High-quality analytical diagrams and plots
├── dashboard/
│   ├── Banking_Risk_Analytics.pbix  # Power BI Desktop report package
│   ├── Dashboard_Guide.md           # Specifications and DAX formulas
│   └── screenshots/                 # Dashboard visual screenshots
├── report/                  # Executive insights and career summary guides
│   ├── Executive_Report.md          # 3-page summary memo for executives
│   ├── Banking_Insights_Report.md   # Breakdown of the 25 specific findings
│   ├── Technical_Documentation.md   # Schema mappings and query catalogue
│   ├── Internship_Report.md         # Deliverables completed at SyntecxHub
│   ├── Recruiter_Project_Summary.md # Recruiter elevator pitch sheet
│   ├── Resume_Bullet_Points.md      # ATS-optimized accomplishments list
│   ├── Project_Talking_Points.md    # Interview narrative strategies
│   ├── Interview_Questions.md       # Technical and strategic Q&A list
│   └── Business_Recommendations.md  # Detailed underwriting guidelines
├── requirements.txt         # Project runtime dependencies
└── LICENSE                  # MIT License
```

---

## 12. Quick Start & Installation

To run the data pipeline, execute validation checks, and open the notebook:

1. **Clone the Repository**:
   ```bash
   git clone https://github.com/Priyan2520/Banking-Risk-Analytics.git
   cd Banking-Risk-Analytics
   ```
2. **Install Python Dependencies**:
   ```bash
   pip install -r requirements.txt
   ```
3. **Run the ETL Pipeline**:
   ```bash
   python scripts/clean_and_normalize.py
   ```
4. **Execute Data Integrity Checks**:
   ```bash
   python scripts/verify_integrity.py
   ```
5. **Open the Analysis Notebook**:
   ```bash
   jupyter notebook notebooks/Banking_Portfolio_EDA.ipynb
   ```

---

## 13. Author Contact & Portfolios

* **Developed by**: Priya Pradeep Nakate  
* **Role**: Data Analytics Intern | SyntecxHub  
* **GitHub**: [Priyan2520](https://github.com/Priyan2520)  
* **LinkedIn**: [Priya Nakate](https://www.linkedin.com/in/priyanakate25/)  
* **Email**: [nakatepriya525@gmail.com](mailto:nakatepriya525@gmail.com)  
* **Portfolio Site**: [Priya Nakate Data Portfolio](https://github.com/Priyan2520)  