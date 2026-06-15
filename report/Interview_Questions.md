# Interview Q&A Guide: Technical & Strategic Banking Analytics

This guide contains **15 technical and strategic interview questions and answers** modeled after retail banking and business intelligence interviews.

---

## Part 1: SQL Relational Queries

### Q1: Why did you choose to use Common Table Expressions (CTEs) rather than subqueries in your SQL scripts?
- **Answer**: "I used CTEs primarily for readability, maintenance, and structural clarity. In credit analytics, we often calculate multi-stage metrics—like first grouping originations by month, and then running growth calculations. A subquery model forces nested parentheses, which becomes hard to read. CTEs isolate the initial aggregations, allowing me to join and calculate window functions in a clean, sequential flow."

### Q2: How did you calculate the Month-over-Month (MoM) originations growth rate in SQL?
- **Answer**: "I used the `LAG()` window function. First, I created a CTE to sum the number of loans and funded capital grouped by year and month. Then, in the primary query, I used `LAG(current_month_apps) OVER (ORDER BY year, month)` to fetch the previous month's volume, calculating the growth rate as:
  $$\text{MoM Growth} = \frac{\text{Current Month} - \text{Previous Month}}{\text{Previous Month}} \times 100$$
  This allows me to calculate growth trends dynamically without self-joining the table."

### Q3: Explain how you performed conditional aggregation in SQL to identify default rates.
- **Answer**: "To calculate default rates by credit grade, I combined `COUNT(CASE WHEN...)` with table joins. In the query, I joined `fact_loan` to `dim_loan_details` (which contains the `loan_status` field). I then ran this count expression:
  ```sql
  COUNT(CASE WHEN dld.loan_status = 'Charged Off' THEN 1 END) * 100.0 / COUNT(*)
  ```
  This divides the number of defaulted (Charged Off) loans by the total loans in that grade to return the default rate."

### Q4: How did you model role-playing dates in your SQL schema?
- **Answer**: "In database warehousing, a role-playing dimension occurs when a single dimension table has multiple relationships to a fact table. In my schema, `fact_loan` contains four date foreign keys: `issue_date_id`, `last_payment_date_id`, `next_payment_date_id`, and `last_credit_pull_date_id`. 
  To support SQL joins, I created four aliases of the `dim_date` table in the queries (e.g. `JOIN dim_date d_issue` and `LEFT JOIN dim_date d_pay`), allowing me to map different dates in a single query."

---

## Part 2: Power BI & DAX Modeling

### Q5: How did you handle role-playing dates in Power BI, and how did you use the `USERELATIONSHIP` function?
- **Answer**: "Power BI does not allow multiple active relationships between two tables because it requires single, unambiguous filter paths. To handle the 4 date columns joining to `dim_date`, I created 1 active relationship (on `issue_date_id`) and 3 inactive relationships. 
  When I needed to calculate collections based on the actual payment date rather than the origination date, I wrote a DAX measure activating the inactive link:
  ```dax
  Payments by Collection Date = 
  CALCULATE(
      [Total Amount Received],
      USERELATIONSHIP(fact_loan[last_payment_date_id], dim_date[datekey])
  )
  ```
  This forces Power BI to filter the date table by the payment date for that specific calculation."

### Q6: What is the difference between `CALCULATE` and `CALCULATETABLE`, and how did you use them?
- **Answer**: "The difference lies in their return type. `CALCULATE` evaluates a single scalar value (like a sum or count) in a modified filter context. `CALCULATETABLE` evaluates and returns a table. 
  I used `CALCULATE` for almost all my measures—such as isolating defaulted loans:
  ```dax
  Bad Loan Applications = CALCULATE([Total Applications], dim_loan_details[loan_status] = "Charged Off")
  ```
  If I needed to create a table containing only high-risk borrowers to pass to another visual, I would use `CALCULATETABLE`."

### Q7: How did you build the DAX measure for the `Bad Loan Recovery Rate`?
- **Answer**: "I defined the recovery rate as cash collected from defaulted loans divided by the original principal funded to those same defaulted loans. I used variables (`VAR`) to calculate these values in the defaulted filter context, and then used the safe `DIVIDE` function to prevent division-by-zero errors:
  ```dax
  Bad Loan Recovery Rate = 
  VAR ChargedOffFunded = CALCULATE([Total Funded Amount], dim_loan_details[loan_status] = "Charged Off")
  VAR ChargedOffReceived = CALCULATE([Total Amount Received], dim_loan_details[loan_status] = "Charged Off")
  RETURN
      DIVIDE(ChargedOffReceived, ChargedOffFunded, 0)
  ```
  This returned a portfolio-wide recovery rate on write-offs of **56.90%**."

---

## Part 3: Python Data Engineering (ETL)

### Q8: Why did you choose Python pandas over other ETL tools (like SQL or PySpark) for this pipeline?
- **Answer**: "I chose pandas because it is lightweight, fast, and ideal for local datasets of this scale. The dataset contains **38,576 records**, which easily fits in memory. Using a distributed engine like PySpark would add unnecessary overhead.
  While SQL is excellent for data transformations once loaded, Python pandas allows me to perform data cleaning (such as regex string trimming, regional mapping, and null evaluations) *before* loading into the database, keeping the database load clean."

### Q9: How did you clean the missing data in `emp_title` and `emp_length` during the ETL process?
- **Answer**: "I used the `.fillna()` and `.replace()` methods in pandas. In the raw dataset, missing job titles were represented by null values or string 'nan' entries. I imputed these to 'Unknown':
  ```python
  df_borrower['emp_title'] = df_borrower['emp_title'].replace({'nan': 'Unknown', 'None': 'Unknown'}).fillna('Unknown')
  ```
  This maintains data integrity, preventing joins from dropping rows with blank job titles while clearly highlighting them as 'Unknown' on our dashboards."

### Q10: What validations did you write in `verify_integrity.py` to ensure referential integrity?
- **Answer**: "I wrote checks to ensure foreign key referential integrity, checking that every foreign key in the fact table has a matching primary key in the dimension tables:
  ```python
  missing_keys = fact_df[~fact_df[fact_fk].isin(dim_df[dim_pk])][fact_fk].unique()
  ```
  I also ran tests to verify primary key uniqueness, checking that `duplicated().any()` returned `False` for all dimension PK columns, and checked that numeric fields (loan amounts, interest rates, DTIs) were within expected bounds."

---

## Part 4: Credit Risk & Banking Strategy

### Q11: Explain the difference between a Star Schema and a Snowflake Schema. Why did you choose a Star Schema?
- **Answer**: "A Star Schema joins conformed dimensions directly to a central fact table, resulting in a single level of joins. A Snowflake Schema normalizes dimension tables further into sub-dimensions (such as splitting `dim_loan_details` into separate tables for purpose and grade). 
  I chose the Star Schema because it reduces join complexity. Power BI performs best with a Star Schema because it minimizes the number of joins, which speeds up visual rendering and card responsiveness."

### Q12: What are conformed dimensions, and why are they important?
- **Answer**: "A conformed dimension is a dimension table that connects to multiple fact tables with the exact same structure and business meaning (for example, a conformed Date or Customer table). 
  They are important because they ensure consistency across reports. If the marketing department and the risk department both filter by the conformed `dim_date` or `dim_geography` table, they will get matching dates and regions, preventing discrepancies in report metrics."

### Q13: What is a Debt-to-Income (DTI) ratio, and why is the 10% tipping point significant?
- **Answer**: "DTI is the ratio of a borrower's monthly debt payments divided by their monthly gross income, representing their leverage and capacity to take on more debt. 
  Our analysis showed that default rates jump by **176 basis points** when a borrower's DTI passes 10%. This indicates that borrower capacity constraints start impacting repayment success past this threshold, suggesting we should adjust rates or tighten rules for applicants crossing this mark."

### Q14: Why was Grade G a loss-making segment, and how do you recommend fixing it?
- **Answer**: "Grade G loans carried a default rate of **31.31%**, but we charged them an average interest rate of only **21.40%**. Even after accounting for collections recovering 56.90% of write-offs, the interest income was insufficient to cover default losses.
  To solve this, I recommended raising interest rates on Grades F and G by **300 basis points** and tightening credit criteria to reduce originations in this segment."

### Q15: Why is the collections department's recovery rate of 56.90% important for credit underwriting?
- **Answer**: "The recovery rate represents the percentage of capital recovered after a loan defaults. This rate acts as a buffer. 
  With a **13.82% default rate** and a **56.90% recovery rate**, our net write-off rate drops to around **5.96%**. This buffer keeps our high-risk portfolios profitable. Underwriters must monitor this recovery rate; if it drops (due to economic downturns or less efficient collections), the portfolio's net cash yield will decrease, requiring us to tighten lending guidelines."
