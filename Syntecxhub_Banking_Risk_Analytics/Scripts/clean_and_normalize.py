# ============================================================================
# AUTHOR: Priya Pradeep Nakate
# ROLE: Data Analytics Intern (Syntecxhub)
# PROJECT: Syntecxhub Banking Risk Analytics
# SCRIPT: clean_and_normalize.py
# DESCRIPTION: Automates cleaning, normalizing, and regional mapping.
# ============================================================================
import os
import pandas as pd

import numpy as np

# Define relative paths based on script location
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
BASE_DIR = os.path.dirname(SCRIPT_DIR)
RAW_DIR = os.path.join(BASE_DIR, "Dataset", "raw")
PROCESSED_DIR = os.path.join(BASE_DIR, "Dataset", "processed")

# Create output directories if they do not exist
os.makedirs(PROCESSED_DIR, exist_ok=True)

# State code mapping for Geography dimension
STATE_MAP = {
    'AL': ('Alabama', 'South'), 'AK': ('Alaska', 'West'), 'AZ': ('Arizona', 'West'),
    'AR': ('Arkansas', 'South'), 'CA': ('California', 'West'), 'CO': ('Colorado', 'West'),
    'CT': ('Connecticut', 'Northeast'), 'DE': ('Delaware', 'South'), 'DC': ('District of Columbia', 'South'),
    'FL': ('Florida', 'South'), 'GA': ('Georgia', 'South'), 'HI': ('Hawaii', 'West'),
    'ID': ('Idaho', 'West'), 'IL': ('Illinois', 'Midwest'), 'IN': ('Indiana', 'Midwest'),
    'IA': ('Iowa', 'Midwest'), 'KS': ('Kansas', 'Midwest'), 'KY': ('Kentucky', 'South'),
    'LA': ('Louisiana', 'South'), 'ME': ('Maine', 'Northeast'), 'MD': ('Maryland', 'South'),
    'MA': ('Massachusetts', 'Northeast'), 'MI': ('Michigan', 'Midwest'), 'MN': ('Minnesota', 'Midwest'),
    'MS': ('Mississippi', 'South'), 'MO': ('Missouri', 'Midwest'), 'MT': ('Montana', 'West'),
    'NE': ('Nebraska', 'Midwest'), 'NV': ('Nevada', 'West'), 'NH': ('New Hampshire', 'Northeast'),
    'NJ': ('New Jersey', 'Northeast'), 'NM': ('New Mexico', 'West'), 'NY': ('New York', 'Northeast'),
    'NC': ('North Carolina', 'South'), 'ND': ('North Dakota', 'Midwest'), 'OH': ('Ohio', 'Midwest'),
    'OK': ('Oklahoma', 'South'), 'OR': ('Oregon', 'West'), 'PA': ('Pennsylvania', 'Northeast'),
    'RI': ('Rhode Island', 'Northeast'), 'SC': ('South Carolina', 'South'), 'SD': ('South Dakota', 'Midwest'),
    'TN': ('Tennessee', 'South'), 'TX': ('Texas', 'South'), 'UT': ('Utah', 'West'),
    'VT': ('Vermont', 'Northeast'), 'VA': ('Virginia', 'South'), 'WA': ('Washington', 'West'),
    'WV': ('West Virginia', 'South'), 'WI': ('Wisconsin', 'Midwest'), 'WY': ('Wyoming', 'West')
}

# Pre-defined loan purpose surrogate keys to ensure exact matching
PURPOSE_KEYS = {
    'Debt consolidation': 'P01', 'car': 'P02', 'credit card': 'P03',
    'educational': 'P04', 'home improvement': 'P05', 'house': 'P06',
    'major purchase': 'P07', 'medical': 'P08', 'moving': 'P09',
    'other': 'P10', 'renewable_energy': 'P11', 'small business': 'P12',
    'vacation': 'P13', 'wedding': 'P14'
}

def clean_string_columns(df):
    """Trims whitespaces and converts column headers to lowercase."""
    df.columns = [col.lower() for col in df.columns]
    for col in df.select_dtypes(include=['object']).columns:
        df[col] = df[col].astype(str).str.strip()
    return df

def run_etl():
    print("Starting ETL Pipeline: Clean and Normalize Data...")
    
    # ---------------------------------------------------------
    # 1. PROCESS BORROWER DIMENSION
    # ---------------------------------------------------------
    borrower_path = os.path.join(RAW_DIR, "BORROWER_DIMENSION.csv")
    print(f"Reading: {borrower_path}")
    df_borrower = pd.read_csv(borrower_path)
    df_borrower = clean_string_columns(df_borrower)
    
    # Handle missing values
    df_borrower['emp_title'] = df_borrower['emp_title'].replace({'nan': 'Unknown', 'None': 'Unknown'}).fillna('Unknown')
    df_borrower['emp_length'] = df_borrower['emp_length'].replace({'nan': 'Unknown', 'None': 'Unknown'}).fillna('Unknown')
    
    # Derive income category
    def categorize_income(income):
        if income < 50000:
            return 'Low'
        elif income <= 100000:
            return 'Medium'
        else:
            return 'High'
            
    df_borrower['income_category'] = df_borrower['annual_income'].apply(categorize_income)
    
    # Split into dim_customer
    df_customer = df_borrower[['borrower_id', 'annual_income', 'home_ownership', 'income_category']].copy()
    customer_out = os.path.join(PROCESSED_DIR, "dim_customer.csv")
    df_customer.to_csv(customer_out, index=False)
    print(f"Saved: {customer_out} ({len(df_customer)} rows)")
    
    # Split into dim_employment
    df_employment = df_borrower[['borrower_id', 'emp_length', 'emp_title']].copy()
    employment_out = os.path.join(PROCESSED_DIR, "dim_employment.csv")
    df_employment.to_csv(employment_out, index=False)
    print(f"Saved: {employment_out} ({len(df_employment)} rows)")

    # ---------------------------------------------------------
    # 2. PROCESS GEOGRAPHY DIMENSION
    # ---------------------------------------------------------
    geo_path = os.path.join(RAW_DIR, "GEOGRAPHIC_DIMENSION.csv")
    print(f"Reading: {geo_path}")
    df_geo = pd.read_csv(geo_path)
    df_geo = clean_string_columns(df_geo)
    
    # Enrich geography details
    geo_records = []
    for state_code in df_geo['state_code'].unique():
        if state_code in STATE_MAP:
            state_name, region = STATE_MAP[state_code]
            geo_records.append({
                'state_code': state_code,
                'state_name': state_name,
                'region': region
            })
        else:
            # Fallback if state is missing in map
            geo_records.append({
                'state_code': state_code,
                'state_name': state_code,
                'region': 'Other'
            })
            
    df_geo_enriched = pd.DataFrame(geo_records)
    geo_out = os.path.join(PROCESSED_DIR, "dim_geography.csv")
    df_geo_enriched.to_csv(geo_out, index=False)
    print(f"Saved: {geo_out} ({len(df_geo_enriched)} rows)")

    # ---------------------------------------------------------
    # 3. PROCESS DATE DIMENSION
    # ---------------------------------------------------------
    date_path = os.path.join(RAW_DIR, "Date_Dimension_tab.csv")
    print(f"Reading: {date_path}")
    df_date = pd.read_csv(date_path)
    df_date = clean_string_columns(df_date)
    
    # Save standard date table
    date_out = os.path.join(PROCESSED_DIR, "dim_date.csv")
    df_date.to_csv(date_out, index=False)
    print(f"Saved: {date_out} ({len(df_date)} rows)")

    # ---------------------------------------------------------
    # 4. PROCESS LOANS DIMENSION (GRADE, PURPOSE, DETAILS)
    # ---------------------------------------------------------
    loans_dim_path = os.path.join(RAW_DIR, "LOANS_DIMENSION.csv")
    print(f"Reading: {loans_dim_path}")
    df_loans_dim = pd.read_csv(loans_dim_path)
    df_loans_dim = clean_string_columns(df_loans_dim)
    
    # 4.1 Normalize Loan Purpose
    purposes = sorted(df_loans_dim['purpose'].unique())
    purpose_records = []
    for p in purposes:
        purpose_id = PURPOSE_KEYS.get(p, f"P{len(purpose_records)+1:02d}")
        purpose_records.append({'purpose_id': purpose_id, 'purpose': p})
    df_purpose = pd.DataFrame(purpose_records).sort_values('purpose_id')
    purpose_out = os.path.join(PROCESSED_DIR, "dim_loan_purpose.csv")
    df_purpose.to_csv(purpose_out, index=False)
    print(f"Saved: {purpose_out} ({len(df_purpose)} rows)")
    
    # Create helper dictionary for mapping purposes
    purpose_map = dict(zip(df_purpose['purpose'], df_purpose['purpose_id']))
    
    # 4.2 Normalize Loan Grade
    # Extract unique grades and subgrades, sorting them logically (e.g. A1, A2, ...)
    df_grades_raw = df_loans_dim[['grade', 'sub_grade']].drop_duplicates().sort_values(['grade', 'sub_grade']).reset_index(drop=True)
    grade_records = []
    for idx, row in df_grades_raw.iterrows():
        grade_id = f"G{idx+1:02d}"
        grade_records.append({
            'grade_id': grade_id,
            'grade': row['grade'],
            'sub_grade': row['sub_grade']
        })
    df_grade = pd.DataFrame(grade_records)
    grade_out = os.path.join(PROCESSED_DIR, "dim_loan_grade.csv")
    df_grade.to_csv(grade_out, index=False)
    print(f"Saved: {grade_out} ({len(df_grade)} rows)")
    
    # Create helper dictionary for mapping grades
    grade_map = dict(zip(df_grade['sub_grade'], df_grade['grade_id']))
    
    # 4.3 Build dim_loan_details
    df_loans_dim['purpose_id'] = df_loans_dim['purpose'].map(purpose_map)
    df_loans_dim['grade_id'] = df_loans_dim['sub_grade'].map(grade_map)
    
    df_loan_details = df_loans_dim[['dim_loan_id', 'term', 'loan_status', 'verification_status', 'purpose_id', 'grade_id']].copy()
    loan_details_out = os.path.join(PROCESSED_DIR, "dim_loan_details.csv")
    df_loan_details.to_csv(loan_details_out, index=False)
    print(f"Saved: {loan_details_out} ({len(df_loan_details)} rows)")

    # ---------------------------------------------------------
    # 5. PROCESS LOANS FACT
    # ---------------------------------------------------------
    fact_path = os.path.join(RAW_DIR, "LOANS_FACT.csv")
    print(f"Reading: {fact_path}")
    df_fact = pd.read_csv(fact_path)
    df_fact = clean_string_columns(df_fact)
    
    # Save standard fact table
    fact_out = os.path.join(PROCESSED_DIR, "fact_loan.csv")
    df_fact.to_csv(fact_out, index=False)
    print(f"Saved: {fact_out} ({len(df_fact)} rows)")

    print("ETL Pipeline finished successfully!")

if __name__ == "__main__":
    run_etl()
