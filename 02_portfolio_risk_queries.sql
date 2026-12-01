-- ============================================================================
-- Project: Loan Portfolio Data Quality Audit & Credit Risk Analysis
-- File: 02_portfolio_risk_queries.sql
-- Author: Momina Javed | MS Statistics
-- ============================================================================

-- 1. POST-INGESTION DATA QUALITY & INTEGRITY CHECKS
SELECT 
    COUNT(*) AS total_records,
    COUNT(DISTINCT loan_id) AS unique_loans,
    SUM(CASE WHEN loan_amount <= 0 OR loan_amount IS NULL THEN 1 ELSE 0 END) AS invalid_loan_amounts,
    SUM(CASE WHEN credit_score < 300 OR credit_score > 850 OR credit_score IS NULL THEN 1 ELSE 0 END) AS invalid_credit_scores,
    SUM(CASE WHEN dti_ratio > 50 THEN 1 ELSE 0 END) AS high_dti_flags
FROM clean_loan_portfolio;

-- 2. PORTFOLIO EXPOSURE & DEFAULT RATE BY LOAN GRADE
SELECT 
    loan_grade,
    COUNT(*) AS total_loans,
    ROUND(SUM(loan_amount), 2) AS total_exposure_usd,
    ROUND(AVG(interest_rate), 2) AS avg_interest_rate,
    ROUND(AVG(credit_score), 0) AS avg_credit_score,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) AS defaulted_loans,
    ROUND(
        100.0 * SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) / COUNT(*), 
        2
    ) AS default_rate_pct
FROM clean_loan_portfolio
GROUP BY loan_grade
ORDER BY loan_grade;

-- 3. CREDIT RISK TIER SEGMENTATION (HIGH VS. MEDIUM VS. LOW RISK)
SELECT 
    risk_tier,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS portfolio_share_pct,
    ROUND(AVG(annual_income), 0) AS avg_annual_income,
    ROUND(AVG(lti_ratio), 3) AS avg_loan_to_income_ratio,
    ROUND(
        100.0 * SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) / COUNT(*), 
        2
    ) AS default_rate_pct
FROM clean_loan_portfolio
GROUP BY risk_tier
ORDER BY default_rate_pct DESC;

-- 4. MONTHLY ORIGINATION & CHARGED-OFF TREND (COHORT TRACKING)
WITH monthly_metrics AS (
    SELECT 
        issue_month,
        COUNT(*) AS loans_issued,
        SUM(loan_amount) AS monthly_volume,
        SUM(CASE WHEN loan_status = 'Charged Off' THEN loan_amount ELSE 0 END) AS defaulted_volume
    FROM clean_loan_portfolio
    GROUP BY issue_month
)
SELECT 
    issue_month,
    loans_issued,
    ROUND(monthly_volume, 2) AS monthly_volume,
    ROUND(defaulted_volume, 2) AS defaulted_volume,
    ROUND(100.0 * defaulted_volume / NULLIF(monthly_volume, 0), 2) AS loss_rate_pct
FROM monthly_metrics
ORDER BY issue_month;
