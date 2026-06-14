# Resume, LinkedIn, & Career Preparation Guide

This guide provides materials to help you feature this project on your resume, post about it on LinkedIn, and prepare for interviews. All descriptions are written to sound authentic and focus on the business results of your work.

---

## 1. Resume Bullet Points (ATS-Friendly)

Add these bullet points under your **Projects** or **Technical Experience** section:

### Syntecxhub — Data Analytics Intern (15 May 2025 – 22 May 2025)
**Project: Banking Risk Analytics & Loan Portfolio Intelligence Dashboard**
**Tools used**: Power BI, SQL (PostgreSQL/SQL Server), Python (pandas), Star Schema Data Modeling.


* **Database Design**: Rebuilt a flat 38k-row loan dataset into a normalized Star Schema containing a central Fact table and six Dimension tables (Customer, Employment, Geography, Date, Grade, and Purpose) to speed up analytical queries and prevent redundant data.
* **SQL Querying**: Wrote SQL scripts using Common Table Expressions (CTEs), window functions, and table joins to analyze default trends, calculate Month-over-Month (MoM) originations growth, and spot geographic risk patterns.
* **Power BI Dashboard**: Created an interactive 6-page dashboard featuring an Executive Summary, Loan Portfolio Deep-Dive, Borrower Risk Analysis, and Geographic Performance. Implemented inactive relationships in DAX using `USERELATIONSHIP` to report on multiple dates (issue date, payment date, credit pull).
* **Data Preparation**: Programmed a Python data pipeline using pandas to handle missing records (mapping null employment fields to "Unknown"), format text casing, calculate income categories, and check referential integrity constraints across the database.
* **Risk Insights**: Discovered a key interest rate pricing mismatch where 60-month terms defaulted at 22.34% but were priced only 3.8% higher than 36-month terms (10.71% default), recommending a 250 basis point increase to protect interest margins.

---

## 2. LinkedIn Post Template

Share your project with your network using this draft:

```text
I just finished a new project analyzing loan default trends and credit risk using SQL, Python, and Power BI. 

Lending institutions rely on clear data to manage credit risk and make pricing decisions. For this project, I processed a dataset of 38,000 loans to see where default risks were clustered and how the bank could optimize its rates.

Here are the key parts of the project:
1. Data Design: Evolved flat csv files into a normalized Star Schema database model to optimize query speed and reporting structure.
2. Data Prep: Wrote a Python script using pandas to handle missing data, format text, and map geographic state codes to regions.
3. SQL Queries: Authored queries using window functions and CTEs to calculate growth trends and analyze customer segments.
4. Power BI Reporting: Built a 6-page interactive dashboard showing portfolio yields, borrower demographics, and regional risk maps.
5. Findings: Discovered that small business loans carry our highest default risk (25.6%) and that 60-month loans are underpriced relative to their default rate (22.3%).

You can check out my SQL scripts, python files, and full documentation on my GitHub repository here:
👉 https://github.com/Priyan2520/Syntecxhub_Banking_Risk_Analytics

I'd love to get your thoughts on this! If you work in risk or analytics, how does your team track default concentrations?

#dataanalytics #powerbi #sql #python #riskmanagement #banking #portfolioanalytics
```

---

## 3. Interview Talking Points (STAR Method)

When discussing this project in interviews, structure your answers using the **Situation, Task, Action, Result (STAR)** framework.

### Question: "Can you tell me about a time you handled messy data and prepared it for analysis?"
* **Situation**: I worked with a raw lending dataset containing 38,000 loan records. The files were flat, contained missing employment data, had inconsistent spacing, and lacked regional categories.
* **Task**: I needed to clean the data, normalize it into a relational database schema, and enrich it to support geographic and demographic reports in Power BI.
* **Action**: I wrote a Python script using `pandas` to trim trailing spaces, replace missing employment titles with "Unknown", and map state abbreviations to regions. I then split the data into a conformed Star Schema. I also wrote a testing script (`verify_integrity.py`) to double-check that all primary keys were unique and that every foreign key in the fact table successfully joined to its dimension table.
* **Result**: The cleaned files had zero referential integrity errors. By normalising the tables, I reduced the file size, optimized query performance, and set up a clean structure for the Power BI dashboard.

### Question: "How do you translate technical findings into recommendations for business leaders?"
* **Situation**: While analyzing the loan portfolio using SQL and Power BI, I found several areas where the bank's pricing did not match the risk of the borrowers.
* **Task**: I needed to present these findings to executive stakeholders in a clear, non-technical way and offer actionable steps.
* **Action**: I wrote a management report summarizing the findings. I highlighted two critical issues: 60-month loans defaulted at 22.34% (double the 36-month rate) but were only priced 3.8% higher, and Grade G loans operated at a net loss because their default rate (31.31%) was higher than their interest rate (21.40%). 
* **Result**: I proposed a 250 basis point increase for 60-month loans and a 300 basis point increase for Grade F/G loans. This translates technical data directly into profit-protecting credit policies.
