# Data Dictionary & Star Schema Guide

This guide details the schema and relationships of our processed data warehouse model. The data is organized in a Star Schema format, optimized for analytical queries and Power BI reporting.

---

## 1. Schema Diagram
The model centers on a single fact table representing loan originations, surrounded by descriptive dimensions.

```mermaid
erDiagram
    fact_loan {
        int fact_loan_id PK
        int borrower_id FK
        int dim_loan_id FK
        string state_code FK
        string issue_date_id FK
        string last_payment_date_id FK
        string next_payment_date_id FK
        string last_credit_pull_date_id FK
        double loan_amount
        double int_rate
        double installment
        double total_payment
        double dti
        string application_type
    }
    dim_customer {
        int borrower_id PK
        double annual_income
        string home_ownership
        string income_category
    }
    dim_employment {
        int borrower_id PK
        string emp_length
        string emp_title
    }
    dim_loan_details {
        int dim_loan_id PK
        string term
        string loan_status
        string verification_status
        string purpose_id FK
        string grade_id FK
    }
    dim_loan_purpose {
        string purpose_id PK
        string purpose
    }
    dim_loan_grade {
        string grade_id PK
        string grade
        string sub_grade
    }
    dim_geography {
        string state_code PK
        string state_name
        string region
    }
    dim_date {
        string datekey PK
        int day
        int month
        int year
        int quarter
        string dayofweek
        string monthname
        string isweekend
    }

    fact_loan }|--|| dim_customer : "links via borrower_id (1:1/1:N)"
    dim_customer ||--|| dim_employment : "links via borrower_id (1:1)"
    fact_loan }|--|| dim_loan_details : "links via dim_loan_id (M:1)"
    dim_loan_details }|--|| dim_loan_purpose : "links via purpose_id (M:1)"
    dim_loan_details }|--|| dim_loan_grade : "links via grade_id (M:1)"
    fact_loan }|--|| dim_geography : "links via state_code (M:1)"
    fact_loan }|--|| dim_date : "links via issue_date_id (M:1, Active)"
    fact_loan }|--|| dim_date : "links via last_payment_date_id (M:1, Inactive)"
    fact_loan }|--|| dim_date : "links via next_payment_date_id (M:1, Inactive)"
    fact_loan }|--|| dim_date : "links via last_credit_pull_date_id (M:1, Inactive)"
```

---

## 2. Table Definitions & Column Details

### 2.1 Fact Table: `fact_loan`
Contains the core numeric measures of the lending portfolio and foreign keys linking to all dimension tables.

| Column Name | Data Type | Description | Business Meaning |
|---|---|---|---|
| `fact_loan_id` | `int` | Primary Key. Unique loan identifier. | Transaction reference number. |
| `loan_amount` | `double` | Numeric. Value of loan disbursed. | Principal capital disbursed to the borrower. |
| `int_rate` | `double` | Numeric. Annual interest rate. | Cost of debt charged to borrower (e.g. 0.1205 for 12.05%). |
| `installment` | `double` | Numeric. Monthly repayment amount. | Obligated monthly payment due from the borrower. |
| `total_payment` | `double` | Numeric. Cumulative collections. | Total amount collected so far (principal + interest). |
| `dti` | `double` | Numeric. Debt-to-Income ratio. | Borrower's monthly debt payments divided by monthly income. |
| `application_type` | `string` | Categorical. Joint or single application. | Tracks if the borrower is individual or joint. |
| `dim_loan_id` | `int` | Foreign Key. Links to `dim_loan_details`. | Joins to contract details. |
| `borrower_id` | `int` | Foreign Key. Links to customer dimensions. | Joins to customer demographic and employment data. |
| `state_code` | `string` | Foreign Key. Links to `dim_geography`. | Joins to state location details. |
| `issue_date_id` | `string` | Foreign Key. Links to `dim_date`. | The date the loan was originated (Active Join). |
| `last_payment_date_id` | `string` | Foreign Key. Links to `dim_date`. | The date the last payment was received (Inactive Join). |
| `next_payment_date_id` | `string` | Foreign Key. Links to `dim_date`. | The next scheduled payment date (Inactive Join). |
| `last_credit_pull_date_id`| `string` | Foreign Key. Links to `dim_date`. | The date of the most recent credit pull (Inactive Join). |

---

### 2.2 Customer Dimension: `dim_customer`
Stores demographic and high-level financial information about the borrowers.

| Column Name | Data Type | Description | Business Meaning |
|---|---|---|---|
| `borrower_id` | `int` | Primary Key. Unique customer identifier. | Unique ID for each customer. |
| `annual_income` | `double` | Numeric. Gross yearly income. | Stated gross annual earnings of the borrower. |
| `home_ownership` | `string` | Categorical. Home status. | Residential status: RENT, MORTGAGE, OWN, or OTHER. |
| `income_category` | `string` | Categorical. Income bucket. | High-level income tier: Low (<$50k), Medium ($50k-$100k), High (>$100k). |

---

### 2.3 Employment Dimension: `dim_employment`
Holds details regarding the borrower's professional history.

| Column Name | Data Type | Description | Business Meaning |
|---|---|---|---|
| `borrower_id` | `int` | Primary Key / Foreign Key. Links to customer. | Joins to customer details (1-to-1 relationship). |
| `emp_title` | `string` | Text. Borrower's job title. | Stated profession/employer name (imputed to "Unknown" if blank). |
| `emp_length` | `string` | Text. Duration of employment. | Tenure at current employer (e.g. "10+ years", "< 1 year", "Unknown"). |

---

### 2.4 Loan Details Dimension: `dim_loan_details`
Maintains the contract terms and repayment status of each loan.

| Column Name | Data Type | Description | Business Meaning |
|---|---|---|---|
| `dim_loan_id` | `int` | Primary Key. Unique contract config key. | Code representing a unique set of contract terms. |
| `term` | `string` | Text. Term duration. | Maturity period of the loan: "36 months" or "60 months". |
| `loan_status` | `string` | Text. Loan lifecycle status. | Repayment status: Fully Paid, Current, or Charged Off (defaulted). |
| `verification_status`| `string` | Text. Underwriting verification flag. | Indicates if the borrower's income was verified, source verified, or not verified. |
| `purpose_id` | `string` | Foreign Key. Links to `dim_loan_purpose`. | Code representing the reason for the loan. |
| `grade_id` | `string` | Foreign Key. Links to `dim_loan_grade`. | Code representing credit grade risk. |

---

### 2.5 Loan Purpose Dimension: `dim_loan_purpose`
Standardized mapping table for the loan's purpose.

| Column Name | Data Type | Description | Business Meaning |
|---|---|---|---|
| `purpose_id` | `string` | Primary Key. Unique purpose code. | Surrogate code from `P01` to `P14`. |
| `purpose` | `string` | Text. Loan category description. | Reason for borrowing: Debt consolidation, credit card, car, business, etc. |

---

### 2.6 Loan Grade Dimension: `dim_loan_grade`
Standardized mapping table for risk classification.

| Column Name | Data Type | Description | Business Meaning |
|---|---|---|---|
| `grade_id` | `string` | Primary Key. Unique grade code. | Surrogate code from `G01` to `G35`. |
| `grade` | `string` | Text. Macro risk grade. | Broad risk rating assigned by underwriting (A to G). |
| `sub_grade` | `string` | Text. Micro risk grade. | Granular risk rating (A1 to G5). |

---

### 2.7 Geography Dimension: `dim_geography`
Contains regional location data for spatial reporting.

| Column Name | Data Type | Description | Business Meaning |
|---|---|---|---|
| `state_code` | `string` | Primary Key. US State abbreviation. | Two-letter state postal abbreviation. |
| `state_name` | `string` | Text. Full state name. | Full name of the US State (e.g. Texas, New York). |
| `region` | `string` | Text. Macro geographic region. | Regional classification: Northeast, Midwest, South, West. |

---

### 2.8 Date Dimension: `dim_date`
Conformed calendar dimension supporting time intelligence reporting.

| Column Name | Data Type | Description | Business Meaning |
|---|---|---|---|
| `datekey` | `string` | Primary Key. Calendar key. | Formatted date key (e.g. `11-NOV-2021`). |
| `day` | `int` | Numeric. Day value. | Calendar day of month (1 to 31). |
| `month` | `int` | Numeric. Month number. | Calendar month of year (1 to 12). |
| `year` | `int` | Numeric. Year value. | Calendar year (e.g. 2021). |
| `quarter` | `int` | Numeric. Year quarter. | Calendar quarter of year (1 to 4). |
| `dayofweek` | `string` | Text. Day name. | Day name (e.g. Monday, Tuesday). |
| `monthname` | `string` | Text. Month name. | Calendar month name (e.g. October, November). |
| `isweekend` | `string` | Categorical. Weekend flag. | Indicates if the day is a weekend: "Y" or "N". |
