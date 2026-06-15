# Recruiter Project Summary: Banking Risk Analytics Platform

This document serves as a one-page project overview sheet designed for Technical Recruiters, Hiring Managers, and Talent Acquisition specialists evaluating candidate profiles.

---

## 1. Project Elevator Pitch

Lending institutions generate interest income from loans, but they are vulnerable to **credit default risk**—the financial loss resulting from a borrower's failure to repay.

This project analyzes a retail lending portfolio of **38,576 loans** representing **$435.76 million** in disbursements. While the portfolio is profitable, generating **$473.07 million** in collections (an overall yield of **8.56%**), it carries a **13.82% default rate** (5,333 charged-off accounts). 

### The Solution
To help bank underwriters and executives manage this risk, Priya Nakate developed a data intelligence platform that:
- Cleaned and normalized flat transaction files into a conformed **Star Schema** using Python.
- Maintained **100% database referential integrity** using automated testing scripts.
- Authored **SQL analytics scripts** targeting Month-over-Month volume trends and borrower default cohorts.
- Built a **5-page interactive Power BI dashboard** (Modern Dark Mode) featuring custom DAX measures and role-playing date relationships.
- Discovered a critical pricing mismatch where 60-month term loans defaulted at double the rate of 36-month terms but were only priced 3.8% higher, recommending a **250 bps pricing adjustment** to protect interest margins.

---

## 2. Quantified Project Achievements

* **38,576 Loans Cleaned**: Restructured a flat consumer database into 1 fact and 6 dimension tables using a Python ETL engine.
* **$435.76M Principal Ingested**: Processed and structured $435.76 million in funded loans, tracing $473.07 million in total collections.
* **100% Referential Integrity**: Developed validation checks to test primary key uniqueness, foreign key joins, and value boundaries.
* **Double Default Term Risk Isolated**: Identified that 60-month term loans default at **22.34%** compared to 36-month terms (**10.71%**), exposing an interest rate pricing mismatch.
* **25 Insights Documented**: Generated a comprehensive portfolio evaluation report detailing risk concentrations across credit grades, housing brackets, DTI bounds, and geographic regions.

---

## 3. Technology Stack & Competencies

- **Database Management & SQL**: PostgreSQL, MS SQL Server, table joins, window functions (`LAG()`), CTEs, data aggregation.
- **Programming & Scripting**: Python 3.x, `pandas`, `numpy`, data cleansing, null imputation, regional classification mapping.
- **Business Intelligence & Reporting**: Power BI Desktop, Advanced DAX, role-playing dimensions (`USERELATIONSHIP`), time-intelligence, conditional formatting, cross-filtering.
- **Systems & Architecture**: Star Schema dimensional modeling, entity-relationship diagrams (ERDs), ETL automation.
- **Banking Industry Domain**: Credit default rates, debt-to-income (DTI) bounds, collections recovery rates, interest yield optimization, retail underwriting policy.
- **Version Control & Collaboration**: Git, GitHub, enterprise repository structures.
