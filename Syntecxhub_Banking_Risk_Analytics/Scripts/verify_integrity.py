# ============================================================================
# AUTHOR: Priya Pradeep Nakate
# ROLE: Data Analytics Intern (Syntecxhub)
# PROJECT: Syntecxhub Banking Risk Analytics
# SCRIPT: verify_integrity.py
# DESCRIPTION: Performs referential integrity, unique key, and range tests.
# ============================================================================
import os
import pandas as pd


# Define relative paths based on script location
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
BASE_DIR = os.path.dirname(SCRIPT_DIR)
PROCESSED_DIR = os.path.join(BASE_DIR, "Dataset", "processed")

def test_referential_integrity(fact_df, dim_df, fact_fk, dim_pk, dim_name):
    """Verifies that all values in the fact's FK column exist in the dimension's PK column."""
    missing_keys = fact_df[~fact_df[fact_fk].isin(dim_df[dim_pk])][fact_fk].unique()
    if len(missing_keys) > 0:
        print(f"  [FAIL] Referential Integrity issue with {dim_name}: missing keys in dim: {missing_keys[:10]}")
        return False
    else:
        print(f"  [PASS] Referential Integrity with {dim_name} verified.")
        return True

def run_tests():
    print("Starting Post-ETL Verification tests...")
    
    # Load all tables
    files = {
        'fact_loan': 'fact_loan.csv',
        'dim_customer': 'dim_customer.csv',
        'dim_employment': 'dim_employment.csv',
        'dim_geography': 'dim_geography.csv',
        'dim_date': 'dim_date.csv',
        'dim_loan_purpose': 'dim_loan_purpose.csv',
        'dim_loan_grade': 'dim_loan_grade.csv',
        'dim_loan_details': 'dim_loan_details.csv'
    }
    
    dfs = {}
    for name, filename in files.items():
        filepath = os.path.join(PROCESSED_DIR, filename)
        if not os.path.exists(filepath):
            print(f"[FAIL] Missing processed file: {filepath}")
            return
        dfs[name] = pd.read_csv(filepath)
        print(f"Loaded {name}: {len(dfs[name])} rows")
        
    print("\n--- 1. Primary Key Uniqueness Checks ---")
    pks = {
        'dim_customer': 'borrower_id',
        'dim_employment': 'borrower_id',
        'dim_geography': 'state_code',
        'dim_date': 'datekey',
        'dim_loan_purpose': 'purpose_id',
        'dim_loan_grade': 'grade_id',
        'dim_loan_details': 'dim_loan_id',
        'fact_loan': 'fact_loan_id'
    }
    
    all_pk_passed = True
    for tbl, pk in pks.items():
        df = dfs[tbl]
        if df[pk].duplicated().any():
            dupes = df[df[pk].duplicated()][pk].unique()
            print(f"  [FAIL] Primary Key duplication found in {tbl} on column {pk}. Dupes: {dupes[:5]}")
            all_pk_passed = False
        else:
            print(f"  [PASS] Primary Key in {tbl} ({pk}) is unique.")
            
    print("\n--- 2. Referential Integrity (FK) Checks ---")
    fact = dfs['fact_loan']
    details = dfs['dim_loan_details']
    
    ri_passed = True
    ri_passed &= test_referential_integrity(fact, dfs['dim_customer'], 'borrower_id', 'borrower_id', 'dim_customer')
    ri_passed &= test_referential_integrity(fact, dfs['dim_employment'], 'borrower_id', 'borrower_id', 'dim_employment')
    ri_passed &= test_referential_integrity(fact, dfs['dim_geography'], 'state_code', 'state_code', 'dim_geography')
    ri_passed &= test_referential_integrity(fact, details, 'dim_loan_id', 'dim_loan_id', 'dim_loan_details')
    ri_passed &= test_referential_integrity(fact, dfs['dim_date'], 'issue_date_id', 'datekey', 'dim_date')
    
    # Inactive date checks
    for date_fk in ['last_payment_date_id', 'next_payment_date_id', 'last_credit_pull_date_id']:
        # Filter out nulls/nans which represent missing dates
        valid_fks = fact[fact[date_fk].notna() & (fact[date_fk] != 'nan')]
        missing = valid_fks[~valid_fks[date_fk].isin(dfs['dim_date']['datekey'])][date_fk].unique()
        if len(missing) > 0:
            print(f"  [FAIL] Inactive join check: Missing keys for {date_fk} in dim_date: {missing[:10]}")
            ri_passed = False
        else:
            print(f"  [PASS] Inactive join check for {date_fk} verified.")
            
    # Sub-dimension relationships
    ri_passed &= test_referential_integrity(details, dfs['dim_loan_purpose'], 'purpose_id', 'purpose_id', 'dim_loan_purpose')
    ri_passed &= test_referential_integrity(details, dfs['dim_loan_grade'], 'grade_id', 'grade_id', 'dim_loan_grade')

    print("\n--- 3. Value Constraints & Outlier Audits ---")
    constraints_passed = True
    
    # Check for negative amounts
    if (fact['loan_amount'] < 0).any():
        print("  [FAIL] Negative values found in loan_amount!")
        constraints_passed = False
    else:
        print(f"  [PASS] Loan amounts checked (Min: ${fact['loan_amount'].min():,.2f}, Max: ${fact['loan_amount'].max():,.2f})")
        
    # Check DTI bounds
    if (fact['dti'] < 0).any() or (fact['dti'] > 1.0).any():
        print("  [FAIL] DTI ratios found out of expected range [0, 1]!")
        constraints_passed = False
    else:
        print(f"  [PASS] DTI ratios checked (Min: {fact['dti'].min()*100:.2f}%, Max: {fact['dti'].max()*100:.2f}%)")
        
    # Check Interest Rate bounds
    if (fact['int_rate'] < 0).any() or (fact['int_rate'] > 0.50).any():
        print("  [FAIL] Interest rates found out of expected range [0, 0.5]!")
        constraints_passed = False
    else:
        print(f"  [PASS] Interest rates checked (Min: {fact['int_rate'].min()*100:.2f}%, Max: {fact['int_rate'].max()*100:.2f}%)")

    # Final verdict
    print("\n=============================================")
    if all_pk_passed and ri_passed and constraints_passed:
        print("VERDICT: [SUCCESS] All data validation checks passed.")
    else:
        print("VERDICT: [FAIL] Some validation checks failed. See details above.")
    print("=============================================")

if __name__ == "__main__":
    run_tests()
