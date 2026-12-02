# Loan Default Risk & Portfolio Exposure Analysis

An end-to-end credit risk analytics project evaluating **32,560 consumer loans** (`$74.16M` total default exposure) to identify high-risk borrower segments, Loan-to-Income (LTI) vulnerability thresholds, and loan-intent loss drivers using **Python**, **SQL Server**, and **Power BI**.

---

## Executive Portfolio Snapshot

| Metric | Value | Business Context |
| :--- | :--- | :--- |
| **Total Loans Analyzed** | **32,560** | 100% cleaned & validated loan portfolio |
| **Total Defaulted Loans** | **6,828** | Confirmed loan defaults / charge-offs |
| **Overall Default Rate %** | **20.97%** | \~1 in 5 loans resulted in default |
| **Total Default Exposure** | **\$74.16M** | `$74,159,300` total principal at risk |

---

## Project Motive & Business Questions

In consumer lending, default risk is heavily concentrated in specific borrower segments rather than spread evenly across the portfolio. This project builds a reproducible analytics pipeline—from raw data cleaning to centralized SQL risk modeling and interactive BI reporting—to answer five core underwriting questions:

1. **Portfolio Baseline:** What is the overall loan volume, default count, default rate (`%`), and total principal exposure?
2. **Credit Grade Sensitivity:** How steeply does default rate escalate from prime (`Grade A`) to subprime (`Grade E`), and which grades hold the highest dollar exposure?
3. **Repayment Burden (LTI Ratio):** At what Loan-to-Income (`LTI`) threshold does default probability spike across borrower income tiers?
4. **Loan Intent Concentration:** Which borrowing purposes account for the largest share of defaulted capital?
5. **High-Value Default Identification:** Which individual defaulted accounts represent the highest principal exposure requiring priority review?

---

## End-to-End Technical Architecture

```text
Raw Dataset (.csv) ──▶ Python (.ipynb) ──▶ cleaned_loans.csv ──▶ SQL Server (View & CTEs) ──▶ Power BI (.pbix)
```

1. **Data Ingestion & Cleaning (Python):**
   * Audited raw borrower demographics, income, loan grade, interest rate, loan amount, and default status flags.
   * Handled missing values, standardized data types/labels, removed anomalies, and exported `cleaned_loans.csv` (`32,560` rows, `14` columns).
2. **Semantic Feature Engineering & Validation (SQL Server):**
   * Loaded `dbo.cleaned_loans` into `LoanRiskDB` and created a reusable analytical view (`dbo.vw_loan_risk_model`) with four derived risk features:
     * `loan_to_income_ratio`: `loan_amnt / person_income`
     * `default_exposure_amnt`: `CASE WHEN is_default = 1 THEN loan_amnt ELSE 0 END`
     * `LTI_risk_band`: `Low LTI (<15%)`, `Moderate LTI (15%-30%)`, `High LTI (30%+)`
     * `income_tier`: `Low Income (<40k)`, `Middle Income (40k-80k)`, `Upper-Middle (80k-150k)`, `High Income (150k+)`
   * Validated portfolio KPIs and segment breakdowns using SQL `CTE`s and window functions (`OVER ()`).
3. **Interactive BI Reporting (Power BI Desktop):**
   * Connected directly to `dbo.vw_loan_risk_model` in Import mode.
   * Authored four dynamic DAX measures (`Total Loans`, `Total Defaults`, `Default Rate %`, `Default Exposure`) powering a single-page executive dashboard with four dropdown slicers (`Income Tier`, `Loan Grade`, `LTI Risk Band`, `Loan Intent`).

---

## Key Analytical Insights

* **High LTI Borrowers Default at Over 5x the Rate of Low LTI Borrowers:** Borrowers in the **High LTI (30%+)** band exhibit a **62.68%** default rate, compared to **19.01%** in Moderate LTI (`15%–30%`) and **11.87%** in Low LTI (`<15%`).
* **Default Rate Escalates Steeply Across Loan Grades (`A` → `E`):** Default probability climbs from **9.96%** (`Grade A`) and **19.30%** (`Grade B`) to **35.75%** (`Grade C`), **58.58%** (`Grade D`), and **72.46%** (`Grade E`).
* **Middle Grades Carry the Highest Total Dollar Exposure:** While `Grade E` has the highest default percentage (`72.46%`), its exposure is `$3.4M` due to lower volume. **Grade B (`$18.6M`)**, **Grade D (`$18.1M`)**, **Grade C (`$17.9M`)**, and **Grade A (`$16.1M`)** account for the vast majority of financial exposure.
* **Medical & Debt Consolidation Lead Portfolio Exposure:** **Medical (`$17.9M`)** and **Debt Consolidation (`$16.9M`)** generate nearly half of the `$74.16M` total default exposure, followed by Education (`$11.2M`), Personal (`$10.7M`), Venture (`$8.7M`), and Home Improvement (`$8.6M`).

---

## Repository Structure

| File Name | Format | Description |
| :--- | :--- | :--- |
| `raw_loan_dataset.csv` | CSV | Original uncleaned credit and borrower dataset |
| `01_loan_data_cleaning.ipynb` | Jupyter Notebook | Python script for data cleaning, imputation, and export |
| `cleaned_loans.csv` | CSV | Cleaned dataset (`32,560` rows, `14` columns) loaded into SQL Server |
| `02_loan_default_risk_analysis.sql` | SQL | SQL Server view (`dbo.vw_loan_risk_model`) and business validation queries |
| `Loan_Default_Risk_Dashboard.pbix` | Power BI | Interactive single-page executive dashboard with DAX measures & slicers |
| `Loan_Default_Risk_Analysis_Report.docx` | Word Document | Full executive case study report with dashboard visuals & recommendations |

---

## Author

**Nishant Kapoor**\
*Data Analyst | Python • SQL Server • Power BI*

* **LinkedIn:** \[https://www.linkedin.com/in/nishant-kapoor-244903321/\]