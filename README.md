# Banking Risk Analytics & Loan Portfolio Intelligence Dashboard

Developed during a Data Analytics Internship at Syntecxhub, this project analyzes lending performance, borrower risk, loan portfolio trends, and credit exposure using SQL, Python, dimensional modeling, and Power BI.

---

## 🚀 Project Highlights

* **Business Value**: Identified pricing mismatches in 60-month terms (22.34% default vs. 14.83% interest rate) and Grade G loans, proposing specific pricing changes to protect interest margins.
* **Data Engineering**: Restructured a flat 38,000-row dataset into a clean, 100% verified Star Schema (1 Fact, 6 Dimensions) using a custom Python ETL pipeline.
* **SQL Querying**: Wrote relational SQL scripts utilizing window functions (`LAG()`) and Common Table Expressions (CTEs) to track Month-over-Month growth and default rates.
* **Power BI & DAX**: Created a 5-page interactive dashboard using advanced DAX calculations (including `USERELATIONSHIP` to handle inactive joins for payment and credit pull dates).

---

## Project Context

This project was developed during a **Data Analytics Internship at Syntecxhub** (15 May 2025 – 22 May 2025). The goal was to build a business intelligence solution to analyze retail loan originations, profile borrower risk categories, and assess pricing yields. The final deliverables include:
* A normalized, tested Star Schema database model.
* A portfolio-grade Power BI dashboard showing key loan metrics.
* Relational SQL query scripts targeting credit risk.
* Strategic credit underwriting recommendations for the risk committee.

---

## Executive Summary

Lending institutions must balance loan growth with credit risk. This project takes flat, raw transactional data and builds a structured database warehouse model (Star Schema) using Python, SQL, and Power BI.

While the overall portfolio is profitable, returning **$473.07M in collections** (a gross yield of **8.56%**), the aggregate default rate stands at **13.82%** (5,333 write-offs). 

By analyzing borrower demographics, loan terms, and credit grades, this project identifies credit risk concentrations and provides underwriting policy changes to improve portfolio profitability.

---

## Solution Architecture

```text
Raw Data (CSVs) ──> Python ETL (clean_and_normalize.py) ──> Processed Dimensional Tables 
                                                                    │
   ┌────────────────────────────────────────────────────────────────┘
   ▼
Database (SQL Queries) ──> Power BI Data Model ──> DAX Measures ──> Interactive Dashboards
```
*For a detailed look at the ingestion and processing flow, see the [Solution Architecture Guide](file:///c:/Users/Admin/Desktop/Financial%20Loans%20Dataset%20with%20Facts%20and%20Dimensions/Syntecxhub_Banking_Risk_Analytics/Documentation/Solution_Architecture.md).*

---

## Repository Structure

To make this repository easy to navigate, files are organized as follows:

```text
├── Dataset/
│   ├── raw/                 # Original uncleaned data CSVs
│   └── processed/           # Cleaned, normalized dimensional tables
├── Documentation/
│   ├── Solution_Architecture.md # Diagram and description of the system architecture
│   ├── ETL_Pipeline_Guide.md # How the Python scripts clean and normalise data
│   ├── Data_Dictionary.md   # Table structures, columns, and data types
│   ├── SQL_Analysis_Guide.md # Business questions and corresponding SQL queries
│   ├── PowerBI_Dashboard_Guide.md # Dashboard pages, KPI formulas, and DAX details
│   ├── Insights_Report.md   # 25 detailed risk findings from the portfolio
│   ├── Business_Recommendations.md # Actionable underwriting and pricing strategy
│   └── Resume_LinkedIn_Guide.md # ATS resume bullets and interview prep questions
├── SQL/                     # Database setup and analytical scripts
├── Scripts/                 # Python data prep and validation scripts
└── Dashboard_Screenshots/   # Naming standards and placeholders for reports
```

---

## 1. Power BI Dashboards & Visualizations

We created a 5-page reporting suite in Power BI to track performance and support underwriting decisions. 

*(Once you open the Power BI file and export screenshots, save them in the `Dashboard_Screenshots/` directory to display them here)*

### 1.1 Executive Overview
* **Business Purpose**: Provides senior leadership with a quick view of originations and cash collections.
* **Key Visuals**: KPI cards, monthly originations trend line, and loan status split chart.
* Recommended Placement:
  
  ![Executive Overview](Syntecxhub_Banking_Risk_Analytics/Dashboard_Screenshots/executive_overview.png)

### 1.2 Loan Portfolio Analysis
* **Business Purpose**: Drills down into the specific terms and grades of the active loan book.
* **Key Visuals**: Term split comparison, credit grade matrix grid, and income tier treemap.
* Recommended Placement:
  
  ![Loan Portfolio Analysis](Syntecxhub_Banking_Risk_Analytics/Dashboard_Screenshots/loan_portfolio_analysis.png)

### 1.3 Borrower Risk Analysis
* **Business Purpose**: Analyzes borrower characteristics to identify high-default demographics.
* **Key Visuals**: Home ownership risk grid, employment tenure chart, and income vs. default rate scatter plot.
* Recommended Placement:
  
  ![Borrower Risk Analysis](Syntecxhub_Banking_Risk_Analytics/Dashboard_Screenshots/borrower_risk_analysis.png)

### 1.4 KPI Dashboard
* **Business Purpose**: Monitors performance changes over time using time-intelligence metrics.
* **Key Visuals**: Month-over-Month growth cards, YTD cumulative line chart, and monthly growth rate tables.
* Recommended Placement:
  
  ![KPI Dashboard](Syntecxhub_Banking_Risk_Analytics/Dashboard_Screenshots/kpi_dashboard.png)

### 1.5 Risk Segmentation Dashboard
* **Business Purpose**: Isolates risk clusters across multiple variables (DTI, state, grade).
* **Key Visuals**: Geographic map visual, regional comparison matrix, and DTI bucket default tables.
* Recommended Placement:
  
  ![Risk Segmentation Dashboard](Syntecxhub_Banking_Risk_Analytics/Dashboard_Screenshots/risk_segmentation_dashboard.png)

---

## 2. Data Modeling & Star Schema

The raw dataset contains flat records with redundant text labels. To optimize query performance and dashboard speed, we built a **Star Schema** centered on a transaction fact table (`fact_loan`) joined to six lookup dimensions.

```mermaid
erDiagram
    fact_loan }|--|| dim_customer : "links via borrower_id"
    dim_customer ||--|| dim_employment : "links via borrower_id (1:1)"
    fact_loan }|--|| dim_loan_details : "links via dim_loan_id"
    dim_loan_details }|--|| dim_loan_purpose : "links via purpose_id"
    dim_loan_details }|--|| dim_loan_grade : "links via grade_id"
    fact_loan }|--|| dim_geography : "links via state_code"
    fact_loan }|--|| dim_date : "links via issue_date_id (Active)"
```

For a full list of tables and columns, see the [Data Dictionary](file:///c:/Users/Admin/Desktop/Financial%20Loans%20Dataset%20with%20Facts%20and%20Dimensions/Syntecxhub_Banking_Risk_Analytics/Documentation/Data_Dictionary.md).

---

## 3. Python ETL Pipeline

We automated data cleaning and structural validation using two Python scripts:

1. **`clean_and_normalize.py`**: Reads raw CSV files, trims whitespace, standardizes column headers, fills missing values, derives the borrower `income_category`, maps state abbreviations to macro-regions, and exports normalized tables.
2. **`verify_integrity.py`**: Runs tests to verify primary key uniqueness, foreign key referential integrity (checking both active and inactive joins), and value ranges (verifying interest rates and DTIs are within expected bounds).

To run the pipeline and run validation:
```bash
python Syntecxhub_Banking_Risk_Analytics/Scripts/clean_and_normalize.py
python Syntecxhub_Banking_Risk_Analytics/Scripts/verify_integrity.py
```
For more information, see the [ETL Pipeline Guide](file:///c:/Users/Admin/Desktop/Financial%20Loans%20Dataset%20with%20Facts%20and%20Dimensions/Syntecxhub_Banking_Risk_Analytics/Documentation/ETL_Pipeline_Guide.md).

---

## 4. SQL Portfolio Analytics

We wrote SQL scripts to answer business questions on risk, regional performance, and growth.

### Example: Credit Risk by Rating Grade
This query checks if we are pricing high-risk borrowers appropriately relative to their default rate:
```sql
SELECT 
    dlg.grade,
    COUNT(fl.fact_loan_id) AS total_loans,
    SUM(fl.loan_amount) AS total_funded,
    ROUND(AVG(fl.int_rate) * 100, 2) AS avg_int_rate_pct,
    ROUND(
        COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(*), 
        2
    ) AS default_rate_pct,
    ROUND(
        (SUM(fl.total_payment) / SUM(fl.loan_amount)) * 100, 
        2
    ) AS net_repayment_ratio_pct
FROM fact_loan fl
JOIN dim_loan_details dld ON fl.dim_loan_id = dld.dim_loan_id
JOIN dim_loan_grade dlg ON dld.grade_id = dlg.grade_id
GROUP BY dlg.grade
ORDER BY dlg.grade;
```
For more query scripts, see the [SQL Analysis Guide](file:///c:/Users/Admin/Desktop/Financial%20Loans%20Dataset%20with%20Facts%20and%20Dimensions/Syntecxhub_Banking_Risk_Analytics/Documentation/SQL_Analysis_Guide.md).

---

## 5. Key Risk Findings

Our portfolio analysis revealed three critical risk areas:

* **Underpriced Long-Term Loans**: Borrowers with 60-month terms default at **22.34%**, more than double the rate of 36-month terms (**10.71%**). However, we charge only 3.8% more for 60-month loans (14.83% vs 11.03%), which does not cover the risk.
* **Grade G Net Loss**: Grade G loans carry a **31.31%** default rate, but we charge an average interest rate of only **21.40%**. When defaults are factored in, Grade G is a loss-making segment.
* **Small Business Exposure**: One in four small business loans defaults (**25.62%** default rate). Business lending requires collateral to offset this volatility.
* **DTI Tipping Point**: Default rates jump by **176 basis points** when a borrower's DTI ratio passes 10%, indicating a clear underwriting risk threshold.

For a deep dive into these findings, see the [Portfolio Insights Report](file:///c:/Users/Admin/Desktop/Financial%20Loans%20Dataset%20with%20Facts%20and%20Dimensions/Syntecxhub_Banking_Risk_Analytics/Documentation/Insights_Report.md).

---

## 6. Strategic Recommendations

Based on the data, we advise the credit risk committee to implement the following changes:

1. **Adjust Term Pricing**: Increase the base interest rate on all 60-month loans by **250 basis points**. Limit 60-month terms to Grade A or B borrowers and exclude Grades D-G.
2. **Increase Grade G Interest Rates**: Increase Grade F and G interest rates by **300 basis points** to cover default losses.
3. **Enforce Collateral**: Require physical collateral or personal guarantees for all small business loans over $10,000.
4. **Establish Renter Limits**: Cap the maximum debt-to-income (DTI) ratio at **20%** for borrowers who rent.
5. **Expand Northeast Lending**: Focus target marketing in New York, Pennsylvania, and New Jersey, which represent our lowest-risk, highest-yield states.

Read the complete business actions in the [Business Recommendations](file:///c:/Users/Admin/Desktop/Financial%20Loans%20Dataset%20with%20Facts%20and%20Dimensions/Syntecxhub_Banking_Risk_Analytics/Documentation/Business_Recommendations.md).

---

## Tech Stack
* **Database & Querying**: SQL, DDL, DML, PostgreSQL / SQL Server
* **Data Processing**: Python 3.x, pandas, numpy
* **Visualization & BI**: Power BI Desktop, Advanced DAX (Time Intelligence, USERELATIONSHIP)
* **Project Documentation**: Markdown, Mermaid.js

---

## Author & Project Info

* **Author**: Priya Pradeep Nakate
* **Role**: Data Analytics Intern
* **Organization**: Syntecxhub
* **Internship Period**: 15 May 2025 – 22 May 2025
* **GitHub Profile**: [Priyan2520](https://github.com/Priyan2520)
* **LinkedIn Profile**: [Priya Nakate](https://www.linkedin.com/in/priyanakate25/)