# Changelog - Banking Risk Analytics

All notable changes to the **Banking Risk Analytics & Loan Portfolio Intelligence Platform** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.1.0] - 2026-06-15
### Added
- **Repository Restructuring**: Standardized directory hierarchy with root-level `/data`, `/sql`, `/scripts`, `/dashboard`, `/report`, `/notebooks`, and `/images` folders.
- **Jupyter Notebook Analysis**: Added `notebooks/Banking_Portfolio_EDA.ipynb` containing pandas exploratory data analysis and data visualization pipelines.
- **Analytical Chart Export**: Generated high-resolution risk visualizations inside `/images`:
  - `grade_default_rates.png` (Grade risk sorting vs. interest rate spreads)
  - `dti_vs_default.png` (Loan default rates across debt-to-income buckets)
- **Recruiter Career Resources**: Added career-advancement and hiring guides under `/report`:
  - `Executive_Report.md` (Executive summary memo for stakeholders)
  - `Banking_Insights_Report.md` (Breakdown of 25 core risk findings)
  - `Technical_Documentation.md` (Detailed schema mapping and conformed definitions)
  - `Internship_Report.md` (Deliverables summary at SyntecxHub)
  - `Recruiter_Project_Summary.md` (Business-focused elevator pitch)
  - `Resume_Bullet_Points.md` (ATS-optimized accomplishments)
  - `Project_Talking_Points.md` (Interview walkthrough strategies)
  - `Interview_Questions.md` (Technical and strategic Q&A)
  - `Business_Recommendations.md` (Actionable underwriting credit policy recommendations)
- **Metadata Documentation**: Added `PROJECT_OVERVIEW.md`, `CONTRIBUTING.md`, `github_meta.md`, and `linkedin_post.txt` to the root folder.

### Changed
- **Script Pathing Update**: Modified relative directory anchors in `scripts/clean_and_normalize.py` and `scripts/verify_integrity.py` to support the new conformed `/data` folders.
- **Extended Dependencies**: Expanded `requirements.txt` to include plotting runtimes (`matplotlib`, `seaborn`) and Jupyter environment configs (`jupyter`, `ipykernel`).
- **Power BI Guide**: Migrated and enhanced `PowerBI_Dashboard_Guide.md` into `dashboard/Dashboard_Guide.md` with complete DAX definitions and slate styling palettes.

### Removed
- **Legacy Files**: Cleaned up the legacy academic folder `Syntecxhub_Banking_Risk_Analytics/` after successful validation.

---

## [1.0.0] - 2025-05-22
### Added
- **Star Schema Data Model**: Normalised a flat consumer lending database into a central transaction table (`fact_loan`) and six conformed dimensions (`dim_customer`, `dim_employment`, `dim_geography`, `dim_date`, `dim_loan_details`, `dim_loan_purpose`, and `dim_loan_grade`).
- **ETL Cleansing Engine**: Developed `clean_and_normalize.py` to ingest raw CSV tables, standardize text representations, derive borrower income brackets, and group state codes into geographic regions.
- **Integrity Testing Engine**: Created `verify_integrity.py` to enforce foreign key constraints, primary key uniqueness checks, and sanity boundaries (interest rates and DTI ratios).
- **Relational SQL Queries**: Authored queries utilizing CTEs, window functions (`LAG()`), and conditional aggregations to audit defaults, calculate growth, and profile loan grades.
- **Interactive Power BI Suite**: Built a conformed 5-page dashboard using custom DAX logic (including `USERELATIONSHIP` to handle multiple transaction dates against a single date table).
- **Core Insights Analysis**: Discovered high-default concentrations in 60-month terms and Grade G loans, proposing specific pricing changes to protect interest margins.
