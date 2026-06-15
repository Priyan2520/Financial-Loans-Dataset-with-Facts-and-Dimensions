# Internship Report: Banking Risk Analytics Project Deliverables

**Intern Name**: Priya Pradeep Nakate  
**Role**: Data Analytics Intern  
**Organization**: SyntecxHub  
**Internship Period**: 15 May 2025 – 15 June 2025  
**Project Timeline**: Completed within 1 week as part of internship deliverables.

---

## 1. Role & Context

During my internship at **SyntecxHub**, I was embedded in the Risk Analytics department. My primary responsibility was to design and implement a business intelligence solution to analyze retail loan originations, profile borrower risk categories, and assess pricing yields. 

The goal was to transition the bank from static flat-file reporting to an automated, normalized relational data model combined with interactive dashboards, enabling credit risk committees to make data-driven underwriting policy modifications.

---

## 2. Weekly Deliverables & Milestones

The project was executed in a structured, fast-paced 1-week sprint to meet internship timelines:

```text
  ┌──────────────────────────────────────────────────────────┐
  │ 1-Week Project Timeline & Weekly Milestones             │
  ├──────┬───────────────────────────────────────────────────┤
  │ Day1 │ Data profiling, path mapping, and column audits.   │
  │ Day2 │ ETL pipeline development & null values imputation. │
  │ Day3 │ Database schema design (Star Schema normalization).│
  │ Day4 │ Authoring portfolio SQL scripts & risk cohorts.  │
  │ Day5 │ Power BI dashboard page designs & visual cards.   │
  │ Day6 │ Custom DAX formulation & role-playing joins.     │
  │ Day7 │ Integrity testing, validation, and documentation. │
  └──────┴───────────────────────────────────────────────────┘
```

- **Day 1: Ingestion & Data Profiling**: Conducted data audits on flat consumer lending datasets containing **38,576 records**. Identified column types, casing inconsistencies, duplicate borrower IDs, and missing entries.
- **Day 2: ETL Programming**: Developed `scripts/clean_and_normalize.py` using Python (`pandas`, `numpy`). Standardized strings, resolved null values in employment fields, derived income brackets, and mapped states to geographic regions.
- **Day 3: Star Schema Normalization**: Split the cleaned datasets into conformed dimensions and a transaction fact table. Established a database schema containing a central transaction fact table joined to 6 lookup dimension tables.
- **Day 4: SQL Portfolio Analytics**: Authored relational SQL queries utilizing Common Table Expressions (CTEs), table joins, and window functions to compute metrics like Month-over-Month originations growth and credit grade default rates.
- **Day 5: Power BI Card & Chart Design**: Designed the visual layout of a 5-page interactive dashboard suite using a Modern Slate Dark Mode aesthetic. Created cards, trends, treemaps, and regional risk maps.
- **Day 6: Advanced DAX Measure Implementation**: Developed custom DAX calculations (applications, funded volume, collections, default rates, and bad debt recovery rates). Handled role-playing calendar date columns (issue, collection, and pull dates) using `USERELATIONSHIP`.
- **Day 7: Integrity Testing & Documentation**: Created `scripts/verify_integrity.py` to run automated post-ETL tests, verifying primary key uniqueness and foreign key joins. Wrote project documentation, reports, and contributor guidelines.

---

## 3. Technical Learning Outcomes

This internship provided deep practical exposure to enterprise-grade analytics workflows:
1. **Relational Database Engineering**: Learned the mechanics of conformed Star Schema database warehousing, understanding how to optimize join paths and reduce reporting latencies compared to flat-file formats.
2. **Analytical Scripting**: Developed production-ready SQL scripts using advanced window functions and recursive CTE joins to trace borrower trends.
3. **Advanced Business Intelligence**: Gained proficiency in Power BI Desktop and advanced DAX modeling, mastering how to handle inactive relationships, apply conditional visual formatting, and create dynamic filter structures.
4. **Data Pipeline Testing**: Integrated automated validation checks (primary key duplication checks, value boundary constraints) to guarantee database integrity.
5. **Credit Risk Domain Competency**: Acquired foundational banking industry domain knowledge, understanding retail credit portfolios, risk-adjusted pricing spreads, loan default exposure metrics, collections recovery rates, and DTI boundaries.
