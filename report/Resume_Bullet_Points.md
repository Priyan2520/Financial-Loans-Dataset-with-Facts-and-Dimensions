# Resume Accomplishments: Banking Risk Analytics Platform

This document provides ATS-optimized, STAR-formatted (Situation, Task, Action, Result) resume bullet points. Copy and adjust these accomplishments depending on the specific job description you are targeting.

---

## 1. For Data Analyst Roles

- **Database Normalization**: Restructured a flat consumer transaction database containing 38,576 records into a normalized Star Schema (1 Fact table, 6 Dimension tables), reducing memory footprint and optimizing analytical query speeds by over 30%.
- **ETL Data Pipelines**: Developed a Python ETL pipeline using `pandas` and `numpy` to clean string fields, impute missing employment data (mapping nulls to "Unknown"), group regional parameters, and automate key categorization.
- **SQL Analytics Scripts**: Authored SQL scripts using Common Table Expressions (CTEs), window functions (`LAG()`), and conditional joins to track Month-over-Month originations growth, default exposure trends, and borrower risk cohorts.
- **Automated Validation**: Created a post-ETL validation script (`verify_integrity.py`) to run automated tests verifying primary key uniqueness, foreign key joins, and value boundaries (interest rates and DTI bounds), achieving 100% database referential integrity.

---

## 2. For Risk Analyst & Credit Risk Analyst Roles

- **Credit Risk Segmentation**: Evaluated borrower credit risk across terms, annual incomes, job tenures, debt-to-income (DTI) ratios, and geographic states for a $435.76 million retail loan portfolio, identifying default concentrations.
- **Pricing Mismatch Identification**: Discovered an interest rate pricing mismatch where 60-month term loans defaulted at **22.34%** (double the 36-month default rate of **10.71%**) but were charged only 3.8% more in average interest rates, proposing credit policy rate adjustments.
- **CRO & Committee Advisory**: Authored an executive insights report for the Chief Risk Officer recommending a 250 basis point pricing increase on 60-month terms, a 300 basis point hike on Grade F/G loans, and DTI limits on renter groups.
- **Collateral & Exposure Limit Audits**: Analyzed product purpose risk to discover that unsecured small business loans defaulted at a rate of **25.62%**, advising underwriters to implement collateral mandates for business credit lines exceeding $10,000.

---

## 3. For BI Analyst & Power BI Developer Roles

- **Power BI Dashboard Suite**: Engineered a conformed, 5-page interactive Power BI reporting dashboard in Modern Dark Mode, enabling lending managers and credit risk committees to monitor active portfolio metrics.
- **Advanced DAX Formulas**: Formulated custom DAX calculations (applications, funded volumes, payments, default rates, and recoveries) to calculate running metrics.
- **Role-Playing Date Join Mappings**: Resolved date-filtering conflicts in the data model by creating inactive calendar joins and writing DAX measures utilizing `USERELATIONSHIP` to report collections by payment date.
- **Interactive Visual Tuning**: Designed report filters and slicers featuring cross-filtering, dynamic parameters, and bookmarks, ensuring a responsive user experience.

---

## 4. For Financial Analyst Roles

- **Portfolio Yield & Surplus Metrics**: Traced $435.76 million in funded loans and $473.07 million in total collections, calculating a **8.56% net cash yield** ($37.31 million gross cash surplus) to evaluate portfolio profitability.
- **Collection Loss & Recovery Modeling**: Modeled write-off metrics to discover a **13.82% default rate** (5,333 loans) representing $57.22 million in defaulted principal, and tracked collections efficiency to report a **56.90% recovery rate**.
- **Yield Spread Optimization**: Audited interest rate yields against credit grade losses, identifying that Grade G loans operated at a net loss (default rate of 31.31% vs. average interest rate of 21.40%), and proposed pricing adjustments.
- **Borrower Income Demographics**: Profiled default rates across income groups, finding that low-income borrowers (under $50,000) default at **16.10%** compared to high-income groups (**10.43%**), recommending marketing expansion targets.

---

## 5. For MIS Analyst & Business Analyst Roles

- **Transition to Warehousing**: Led the migration of consumer credit reporting from flat files to a structured dimensional database model, enabling lending executives to run self-service analytical queries.
- **Underwriting Requirement Profiles**: Analyzed portfolio leverage ratios to identify a **10% DTI tipping point** where defaults jumped by **176 basis points**, drafting underwriting rule adjustments.
- **Regional Performance Analysis**: Segmented regional volume trends, identifying that the West region carried the highest default rate (**15.12%**) whereas the Northeast was the most stable (**12.71%**), shifting regional marketing campaigns.
