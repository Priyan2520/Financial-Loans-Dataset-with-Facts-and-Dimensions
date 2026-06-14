# Data Modeling Guide

**Project**: Syntecxhub Banking Risk Analytics  
**Architecture**: Star Schema Data Warehouse Model  
**Author**: Priya Pradeep Nakate  
**Role**: Power BI Architect & Senior Data Analyst  

---

## 1. Overview of the Star Schema
A **Star Schema** was designed to support rapid analytical queries and seamless drag-and-drop report development in Power BI. The schema centers on a single fact table (`fact_loan`) representing business transactions (loans issued), surrounded by six descriptive dimension tables.

```mermaid
erDiagram
    FACT_LOAN_FACTS {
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
    DIM_CUSTOMER {
        int borrower_id PK
        double annual_income
        string home_ownership
        string income_category
    }
    DIM_EMPLOYMENT {
        int borrower_id PK, FK
        string emp_length
        string emp_title
    }
    DIM_LOAN_DETAILS {
        int dim_loan_id PK
        string term
        string loan_status
        string verification_status
        string purpose_id FK
        string grade_id FK
    }
    DIM_LOAN_PURPOSE {
        string purpose_id PK
        string purpose
    }
    DIM_LOAN_GRADE {
        string grade_id PK
        string grade
        string sub_grade
    }
    DIM_GEOGRAPHY {
        string state_code PK
        string state_name
        string region
    }
    DIM_DATE {
        string datekey PK
        int day
        int month
        int year
        int quarter
        string dayofweek
        string monthname
        string isweekend
    }

    FACT_LOAN_FACTS }|--|| DIM_CUSTOMER : "links via borrower_id (1:1/1:N)"
    DIM_CUSTOMER ||--|| DIM_EMPLOYMENT : "links via borrower_id (1:1)"
    FACT_LOAN_FACTS }|--|| DIM_LOAN_DETAILS : "links via dim_loan_id (M:1)"
    DIM_LOAN_DETAILS }|--|| DIM_LOAN_PURPOSE : "links via purpose_id (M:1)"
    DIM_LOAN_DETAILS }|--|| DIM_LOAN_GRADE : "links via grade_id (M:1)"
    FACT_LOAN_FACTS }|--|| DIM_GEOGRAPHY : "links via state_code (M:1)"
    FACT_LOAN_FACTS }|--|| DIM_DATE : "links via issue_date_id (M:1)"
    FACT_LOAN_FACTS }|--|| DIM_DATE : "links via last_payment_date_id (M:1)"
    FACT_LOAN_FACTS }|--|| DIM_DATE : "links via next_payment_date_id (M:1)"
    FACT_LOAN_FACTS }|--|| DIM_DATE : "links via last_credit_pull_date_id (M:1)"
```

---

## 2. Table Schemas & Cardinality

### 2.1 Fact Table: `fact_loan`
- **Description**: Stores transaction-level details of each loan. Contains numerical measurements (facts) and foreign keys mapping to all dimensions.
- **Primary Key**: `fact_loan_id` (Unique transaction key)
- **Foreign Keys**:
  - `borrower_id` -> Joins to `dim_customer` and `dim_employment` (Many-to-One)
  - `dim_loan_id` -> Joins to `dim_loan_details` (Many-to-One)
  - `state_code` -> Joins to `dim_geography` (Many-to-One)
  - `issue_date_id` -> Joins to `dim_date` (Many-to-One, Active Relationship)
  - `last_payment_date_id` -> Joins to `dim_date` (Many-to-One, Inactive)
  - `next_payment_date_id` -> Joins to `dim_date` (Many-to-One, Inactive)
  - `last_credit_pull_date_id` -> Joins to `dim_date` (Many-to-One, Inactive)

### 2.2 Dimension Tables

#### A. `dim_customer` (Customer Dimension)
- **Description**: Personal and financial details of the borrower.
- **Key**: `borrower_id` (PK)
- **Fields**: `annual_income`, `home_ownership`, `income_category`

#### B. `dim_employment` (Employment Dimension)
- **Description**: Professional details of the borrower.
- **Key**: `borrower_id` (PK/FK)
- **Fields**: `emp_title`, `emp_length`

#### C. `dim_loan_details` (Loan Details Dimension)
- **Description**: Contract terms, loan lifecycle status, and verification details.
- **Key**: `dim_loan_id` (PK)
- **Fields**: `term`, `loan_status`, `verification_status`, `purpose_id` (FK), `grade_id` (FK)

#### D. `dim_loan_purpose` (Loan Purpose Dimension)
- **Description**: Standardized list of loan reasons with surrogate keys.
- **Key**: `purpose_id` (PK) [Surrogate Key: `P01` to `P14`]
- **Fields**: `purpose`

#### E. `dim_loan_grade` (Loan Grade Dimension)
- **Description**: Credit grade and risk levels assigned by underwriting.
- **Key**: `grade_id` (PK) [Surrogate Key: `G01` to `G35`]
- **Fields**: `grade`, `sub_grade`

#### F. `dim_geography` (Geography Dimension)
- **Description**: Regional location details of borrowers.
- **Key**: `state_code` (PK)
- **Fields**: `state_name`, `region`

#### G. `dim_date` (Date Dimension)
- **Description**: Conformed calendar hierarchy.
- **Key**: `datekey` (PK)
- **Fields**: `day`, `month`, `year`, `quarter`, `dayofweek`, `monthname`, `isweekend`

---

## 3. Power BI Relationship Setup
For clean filtering behavior in Power BI, relationships must be configured as follows:

1. **Active/Inactive Dates**:
   - The primary relationship is between `fact_loan[issue_date_id]` and `dim_date[datekey]` (Active, 1-to-many, Single cross filter direction).
   - Relations for `last_payment_date_id`, `next_payment_date_id`, and `last_credit_pull_date_id` are configured as **Inactive**. In DAX, these are activated dynamically using the `USERELATIONSHIP()` function.
2. **Cross Filter Direction**:
   - Set all cross-filter directions to **Single** (from dimension to fact table). This enforces standard star schema behavior and prevents circular path errors.
3. **Surrogate Keys**:
   - `purpose_id` and `grade_id` serve as surrogate keys, hiding high-cardinality string labels (`PURPOSE`, `SUB_GRADE`) from the fact table, which optimizes Power BI's VertiPaq column-store compression.
