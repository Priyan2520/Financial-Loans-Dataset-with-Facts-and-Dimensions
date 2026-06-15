# Contributing Guidelines - Banking Risk Analytics

Thank you for exploring or contributing to the **Banking Risk Analytics Platform**. Contributions from data engineers, BI architects, and risk analysts are welcome. 

Please follow these guidelines to maintain project structure, code quality, and analytical consistency.

---

## 1. Development Environment Setup

Ensure you have Python 3.8+ and a standard SQL server (PostgreSQL or SQL Server) installed.

1. **Clone the Repository**:
   ```bash
   git clone https://github.com/Priyan2520/Banking-Risk-Analytics.git
   cd Banking-Risk-Analytics
   ```
2. **Install Dependencies**:
   ```bash
   pip install -r requirements.txt
   ```
3. **Download / Verify Raw Data**:
   Ensure raw CSV source tables are placed under `data/raw/` before executing scripts.

---

## 2. Codebase Contribution Standards

### 2.1 Python ETL & Verification Scripts
- **Style**: Follow [PEP 8](https://peps.python.org/pep-0008/) naming conventions (lowercase with underscores).
- **Paths**: Never hardcode absolute file paths. Always use path anchors relative to the script location:
  ```python
  SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
  BASE_DIR = os.path.dirname(SCRIPT_DIR)
  ```
- **Integrity**: Any changes to data transformations must be verified by running the integrity script:
  ```bash
  python scripts/verify_integrity.py
  ```

### 2.2 SQL Analysis Scripts
- **Keywords**: Write all SQL keywords in UPPERCASE (e.g., `SELECT`, `JOIN`, `WHERE`, `GROUP BY`, `CTE`).
- **Structure**: Use Common Table Expressions (CTEs) for multi-stage queries rather than complex nested subqueries to improve readability.
- **Joins**: Always specify explicit joins (e.g., `INNER JOIN`, `LEFT JOIN`) and qualify column names with table aliases.

### 2.3 Power BI & DAX
- **Schema Integrity**: Keep the Star Schema structure. Do not introduce snowflake paths unless approved by the architect.
- **DAX Formatting**: Format complex DAX measures with indentation and variables for readability. Use capital letters for DAX functions (e.g., `CALCULATE`, `DIVIDE`, `USERELATIONSHIP`).

---

## 3. Pull Request (PR) Workflow

1. **Create a Feature Branch**:
   ```bash
   git checkout -b feature/your-improvement-name
   ```
2. **Commit Changes**: Use descriptive, imperative commit messages (e.g., `Update 60-month term rate pricing logic`).
3. **Verify Data Integrity**: Ensure all Python unit tests and SQL scripts execute with zero failures:
   ```bash
   python scripts/clean_and_normalize.py
   python scripts/verify_integrity.py
   ```
4. **Push & Open a PR**: Push to your branch and open a PR against the `main` branch. Provide a summary of modifications, business motivations, and validation results.
