# Interview Questions & Answers Reference

**Project**: Syntecxhub Banking Risk Analytics  
**Objective**: Prepare candidates for Data Analyst, BI Developer, and Risk Analyst roles.  
**Author**: Priya Pradeep Nakate  
**Role**: Data Analytics Intern  
**Organization**: Syntecxhub  
**Internship Period**: 15 May 2025 – 22 May 2025  


---

## 1. Data Warehousing & Modeling

### Q1: Why did you choose a Star Schema over a flat table or a highly normalized Snowflake Schema for this project?
**Answer**: 
- **Performance**: A Star Schema minimizes join paths, reducing the complexity of query execution plans. In Power BI, this translates directly to faster DAX execution times because the VertiPaq engine operates most efficiently when filtering columns in small dimension tables to slice large fact tables.
- **Simplicity**: Business users can easily drag and drop columns without navigating deep, nested snowflake relationships.
- **Normalization**: By extracting credit grades (`dim_loan_grade`) and purposes (`dim_loan_purpose`) from the flat loans dataset, we removed redundant text repetitions, optimizing storage footprints.

### Q2: What are surrogate keys, and where did you use them in this project?
**Answer**:
A surrogate key is an artificial, database-managed key (usually an integer or a short alphanumeric code) that uniquely identifies a record in a dimension table. Unlike a natural key (like a borrower's SSN or name), it has no business meaning and is independent of changes in underlying source databases.
In this project, I created:
1. `purpose_id` (e.g., `P01` to `P14`) in `dim_loan_purpose`.
2. `grade_id` (e.g., `G01` to `G35`) in `dim_loan_grade`.
Using these codes in `dim_loan_details` instead of full strings like "Debt consolidation" or subgrades like "A1" reduces row-width and speeds up index scans.

---

## 2. Data Cleaning & SQL Development

### Q3: What were the main data quality issues in this Kaggle dataset, and how did you resolve them?
**Answer**:
During my initial data audit in Python, I identified several clean-up requirements:
1. **Trailing/Leading Whitespaces**: Text fields such as `term` in `LOANS_DIMENSION` (e.g., `" 36 months"`) and date attributes like `dayofweek` (e.g., `"Saturday "`) had leading/trailing spaces. These would break SQL joins and cause filters to fail. I wrote an automated Python ETL script utilizing `.str.strip()` to trim all text columns.
2. **Missing Employment Titles**: Around 3.73% of borrower job titles were missing. I imputed these with `"Unknown"` to keep records in the dataset without leaving blank fields in the dashboard filter.
3. **Date Formats**: Date keys were strings (e.g. `11-NOV-2021`). I standardized and verified that all transaction dates aligned perfectly with the `dim_date` date table keys to preserve referential integrity.

### Q4: How did you calculate Month-over-Month (MoM) growth rates in SQL?
**Answer**:
I used the SQL window function `LAG()` to pull the previous month's metrics (applications and funded amounts) into the current row's context, ordering by `year` and `month`. I then calculated the percentage growth as:
```sql
ROUND(
    (current_month_funded - prev_month_funded) * 100.0 / NULLIF(prev_month_funded, 0), 
    2
)
```
Using `NULLIF(..., 0)` is a best practice to prevent "divide-by-zero" runtime exceptions.

---

## 3. Power BI & DAX

### Q5: How did you handle the multiple date fields in your fact table (Issue Date, Last Payment Date, etc.) relative to a single Date table?
**Answer**:
In a Star Schema, a date table can only have one active relationship to a fact table. In my model, the active relationship is on `issue_date_id` (the loan origination date). The other relationships (e.g., `last_payment_date_id`) are kept **Inactive**.
To compute metrics based on payment dates, I write DAX measures that programmatically activate the inactive join using `USERELATIONSHIP()`. For example:
```dax
Payments by Payment Date = 
CALCULATE(
    SUM(fact_loan[total_payment]),
    USERELATIONSHIP(fact_loan[last_payment_date_id], dim_date[datekey])
)
```

### Q6: What is the difference between `DIVIDE(A, B)` and `A / B` in DAX, and which did you use?
**Answer**:
I always use `DIVIDE(A, B)`. If the denominator `B` is zero or blank, the `DIVIDE` function automatically handles it by returning an alternative value (defaults to blank), whereas using `A / B` will return a divide-by-zero error or `Infinity` in the visual, which ruins the user experience.

---

## 4. Banking Domain & Risk Analytics

### Q7: If a credit officer wants to reduce default rates, which segments of this portfolio would you advise them to tighten underwriting on?
**Answer**:
Based on my risk analysis:
1. **Low-Grade Loans (Grade D to G)**: Grade D loans show default rates of around 22%, and Grade G exceeds 35%. The bank should tighten approval limits for sub-grades below C5.
2. **High Debt-to-Income (DTI > 20%)**: Borrowers with DTI ratios above 20% show a steep trend of delinquencies. Underwriting should implement stricter debt service limits for this bucket.
3. **Renters vs. Homeowners**: Borrowers renting their homes have default rates nearly double that of borrowers with a mortgage. Underwriters should discount the borrower's capacity score if they do not own property.
