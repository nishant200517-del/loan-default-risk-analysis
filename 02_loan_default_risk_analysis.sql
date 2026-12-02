/* ============================================================================
   File: 02_loan_default_risk_analysis.sql
   Project: Loan Defaulter Risk Dashboard (Python -> SQL Server -> Power BI)
   Database: LoanRiskDB
   Base Table: dbo.cleaned_loans
   ============================================================================ */

USE LoanRiskDB;
GO

-- ----------------------------------------------------------------------------
-- 1. Create / Refresh Risk Model View (dbo.vw_loan_risk_model)
-- Adds loan_to_income_ratio, default_exposure_amnt, income_tier, and lti_risk_band.
-- ----------------------------------------------------------------------------
CREATE OR ALTER VIEW dbo.vw_loan_risk_model AS
SELECT
    customer_id, customer_age, customer_income, home_ownership, employment_duration,
    loan_intent, loan_grade, loan_amnt, loan_int_rate, term_years, historical_default,
	cred_hist_length, Current_loan_status,
    CAST(is_default AS INT) AS is_default,
    CAST(loan_amnt AS FLOAT) / NULLIF(CAST(customer_income AS FLOAT), 0) AS loan_to_income_ratio,
    CASE
        WHEN CAST(is_default AS INT) = 1 THEN CAST(loan_amnt AS DECIMAL(18, 2))
        ELSE CAST(0.00 AS DECIMAL(18, 2))
    END AS default_exposure_amnt,
    CASE
        WHEN CAST(customer_income AS FLOAT) < 40000 THEN 'Low Income (<40k)'
        WHEN CAST(customer_income AS FLOAT) < 80000 THEN 'Middle Income (40k-80k)'
        WHEN CAST(customer_income AS FLOAT) < 150000 THEN 'Upper-Middle (80k-150k)'
        ELSE 'High Income (150k+)'
    END AS income_tier,
    CASE
        WHEN CAST(loan_amnt AS FLOAT) / NULLIF(CAST(customer_income AS FLOAT), 0) < 0.15 THEN 'Low LTI (<15%)'
        WHEN CAST(loan_amnt AS FLOAT) / NULLIF(CAST(customer_income AS FLOAT), 0) < 0.30 THEN 'Moderate LTI (15%-30%)'
        ELSE 'High LTI (30%+)'
    END AS lti_risk_band
FROM dbo.cleaned_loans;
GO
---------------------------------------
select * from dbo.vw_loan_risk_model
------------------------------------


-- ----------------------------------------------------------------------------
-- 2. Portfolio Summary (Headline KPIs)
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*) AS total_loans,
    SUM(is_default) AS total_defaults,
    CAST(100.0 * SUM(is_default) / NULLIF(COUNT(*), 0) AS DECIMAL(5, 2)) AS default_rate_pct,
    SUM(CAST(loan_amnt AS DECIMAL(18, 2))) AS total_loan_exposure,
    SUM(default_exposure_amnt) AS total_default_exposure
FROM dbo.vw_loan_risk_model;

-- ----------------------------------------------------------------------------
-- 3. Default Rate & Exposure by Loan Grade
-- ----------------------------------------------------------------------------
SELECT
    loan_grade,
    COUNT(*) AS total_loans,
    SUM(is_default) AS defaulted_loans,
    CAST(100.0 * AVG(CAST(is_default AS FLOAT)) AS DECIMAL(5, 2)) AS default_rate_pct,
    CAST(AVG(CAST(loan_int_rate AS FLOAT)) AS DECIMAL(5, 2)) AS avg_interest_rate_pct,
    SUM(default_exposure_amnt) AS default_exposure
FROM dbo.vw_loan_risk_model
GROUP BY loan_grade
ORDER BY loan_grade;


-- ----------------------------------------------------------------------------
-- 4. Default Risk by LTI Band (CTE)
-- ----------------------------------------------------------------------------
WITH lti_summary AS (
    SELECT
        lti_risk_band,
        COUNT(*) AS total_loans,
        SUM(is_default) AS defaulted_loans,
        SUM(CAST(loan_amnt AS DECIMAL(18, 2))) AS total_exposure,
        SUM(default_exposure_amnt) AS default_exposure
    FROM dbo.vw_loan_risk_model
    GROUP BY lti_risk_band
)
SELECT
    lti_risk_band,
    total_loans,
    defaulted_loans,
    CAST(100.0 * defaulted_loans / NULLIF(total_loans, 0) AS DECIMAL(5, 2)) AS default_rate_pct,
    total_exposure,
    default_exposure
FROM lti_summary
ORDER BY default_rate_pct DESC;

-- ----------------------------------------------------------------------------
-- 5. Share of Default Exposure by Loan Intent (Window Function)
-- ----------------------------------------------------------------------------
WITH intent_exposure AS (
    SELECT
        loan_intent,
        COUNT(*) AS total_loans,
        CAST(100.0 * AVG(CAST(is_default AS FLOAT)) AS DECIMAL(5, 2)) AS default_rate_pct,
        SUM(default_exposure_amnt) AS default_exposure
    FROM dbo.vw_loan_risk_model
    GROUP BY loan_intent
)
SELECT
    loan_intent,
    total_loans,
    default_rate_pct,
    default_exposure,
    CAST(
        100.0 * default_exposure / NULLIF(SUM(default_exposure) OVER (), 0)
        AS DECIMAL(5, 2)
    ) AS pct_of_total_default_exposure
FROM intent_exposure
ORDER BY default_exposure DESC;

-- ----------------------------------------------------------------------------
-- 6. Top 15 Largest Defaulted Loans
-- ----------------------------------------------------------------------------
SELECT TOP 15
    customer_id,
    customer_age,
    customer_income,
    income_tier,
    loan_grade,
    loan_intent,
    loan_amnt,
    CAST(loan_to_income_ratio AS DECIMAL(6, 2)) AS lti_ratio,
    lti_risk_band,
    historical_default
FROM dbo.vw_loan_risk_model
WHERE is_default = 1
ORDER BY CAST(loan_amnt AS DECIMAL(18, 2)) DESC;
