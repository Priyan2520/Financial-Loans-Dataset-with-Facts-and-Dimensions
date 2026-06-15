# Interview talking Points: Banking Risk Analytics Platform

Use these talking points during interviews to describe your technical work, business decisions, and analytical contributions.

---

## 1. The Project Pitch (2-Minute Summary)
> **Goal**: Provide a quick summary of the project.
- "During my internship at SyntecxHub, I built a Banking Risk Analytics and Loan Portfolio Intelligence Platform. The goal was to help risk managers and lending executives monitor credit risk and optimize pricing for a retail lending portfolio of **38,576 loans** representing **$435.76 million** in disbursements."
- "I built a Python data pipeline to clean the raw transactional files and normalize them into a conformed **Star Schema** model. Then, I wrote advanced **SQL analytics scripts** to trace growth and default exposure trends."
- "Finally, I designed a **5-page interactive Power BI dashboard** (Modern Dark Mode) featuring custom DAX measures. Through the data, I identified that 60-month terms and Grade G loans were severely underpriced relative to default rates. I proposed a **250 basis point increase** on 60-month terms and a **300 basis point hike** on Grades F/G, helping the credit committee protect net interest margins."

---

## 2. Technical Infrastructure (Data warehousing & ETL)
> **Goal**: Highlight data modeling and coding skills.
- **Star Schema Design**: "The raw transactional data was flat and unnormalized. To optimize query performance and reporting speeds, I designed a Star Schema featuring 1 transaction fact table (`fact_loan`) connected to 6 conformed lookup dimensions (Customer, Employment, Geography, Date, Grade, and Purpose). This eliminated redundant labels and optimized join paths."
- **Python Data Cleaning**: "I programmed an ETL pipeline in Python (`pandas`, `numpy`). The script standardizes casings, maps state codes to geographic regions, derives borrower income categories, and imputes null values in employment fields to 'Unknown' to maintain dataset completeness."
- **Referential Integrity Validation**: "To ensure our reports were 100% accurate, I developed a post-ETL testing script (`verify_integrity.py`). This script runs automated checks to test primary key uniqueness, foreign key relationships, role-playing date dimensions, and value boundaries."

---

## 3. SQL & Business Intelligence Reporting
> **Goal**: Highlight database querying and visualization capabilities.
- **SQL Analysis Queries**: "I authored relational SQL queries using Common Table Expressions (CTEs), window functions like `LAG()`, and conditional aggregation. These queries calculated metrics such as Month-over-Month originations growth, risk grading summaries, and leverage-to-default distributions."
- **Power BI DAX Formulation**: "In Power BI, I built a custom 5-page report using a sleek dark theme. All KPIs were calculated dynamically using DAX measures (Total Applications, Funded Volume, Collections, Default Rate, and Recovery Rate). I also resolved date-filtering conflicts by writing DAX measures using `USERELATIONSHIP` to activate inactive joins."
- **Visual Usability**: "I set up report slicers and cross-filtering, ensuring that selecting state clusters on the Geographic page automatically filtered borrower risk grids and KPI growth trends."

---

## 4. Business Insights & Recommendations
> **Goal**: Highlight domain knowledge and analytical value.
- **Term Pricing Mismatch**: "I found that 60-month loans defaulted at **22.34%**, double the 36-month default rate of **10.71%**. However, the bank only charged 3.8% more for 60-month loans, which does not cover the risk. I recommended increasing rates on all 60-month loans by **250 basis points**."
- **Grade G Losses**: "Grade G loans carried a **31.31% default rate** but were charged an average interest rate of **21.40%**, resulting in a net capital loss. I recommended raising interest rates on Grades F and G by **300 basis points**."
- **DTI Tipping Point**: "Default rates scaled up with leverage, but I isolated a critical tipping point at the **10% DTI threshold**. Beyond 10% DTI, default rates jumped by **176 basis points**. I advised capping maximum DTI for renters at **20%**."
- **Business Collateral**: "Unsecured small business loans defaulted at a high rate of **25.62%**, so I recommended requiring physical collateral or personal guarantees for all business credit lines over $10,000."
