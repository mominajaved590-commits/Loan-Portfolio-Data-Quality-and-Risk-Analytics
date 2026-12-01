# Loan Portfolio Data Quality Audit & Credit Risk Analytics (R | SQL | Power BI | Excel VBA)

## Project Overview
An end-to-end data quality validation and credit risk analytics pipeline built using **R (RStudio)**, **SQL**, **Power BI**, and **Microsoft Excel (Pivot Tables, Slicers & VBA Macros)**. This project demonstrates automated anomaly detection, data standardization, portfolio risk segmentation, and executive BI dashboarding on a 1,025-record consumer loan dataset.

## Dashboard Previews

### Power BI Executive Dashboard
![Power BI Credit Risk Dashboard](./powerbi_dashboard_preview.png)

### Excel Automated KPI & Macro Dashboard
![Excel Automated KPI Dashboard](./excel_dashboard_preview.png)

## Pipeline Architecture & Files
1. **`00_generate_raw_data.R` & `raw_loan_portfolio.csv`**: Simulates a 1,025-record raw ingestion dataset containing real-world pipeline defects (duplicate IDs, missing values, invalid ages/credit scores, negative loan amounts, and extreme interest rate outliers).
2. **`01_data_quality_and_risk_audit.R` & `clean_loan_portfolio.csv`**:
   - Audits missingness, exact duplicates, and business-rule violations (`age < 18`, `loan_amount <= 0`, `credit_score` out of `300–850`, `interest_rate > 40%`).
   - Detects statistical income outliers using the **Interquartile Range (IQR)** method.
   - Standardizes categorical loan grades, imputes missing ages via median, engineers `lti_ratio` (Loan-to-Income) and `risk_tier` (`Low`, `Medium`, `High`), and exports **948 validated records**.
3. **`02_portfolio_risk_queries.sql`**: SQL queries for post-ingestion data integrity checks, default rate calculation by loan grade, risk-tier portfolio share, and monthly origination cohort loss tracking.
4. **`03_automated_kpi_report.xlsm`**: Interactive Excel executive report featuring **VBA Macro automation (`Refresh KPI Report`)**, dynamic **Pivot Tables**, **`risk_tier` Slicers**, and multi-chart portfolio breakdowns.
5. **Power BI Executive Dashboard (`.pbix`)**: Interactive BI report featuring KPI cards (**948 Total Loans**, **\$17.87M Total Exposure**, **15.15% Avg Interest Rate**, **675.52 Avg Credit Score**), status breakdown, grade-by-risk exposure, monthly origination trend, and dynamic tile slicers.

## Key Business Insights
- **Data Integrity:** Automated validation isolated and removed **77 corrupted/duplicate records (~7.5% defect rate)** prior to BI reporting, preventing skewed interest-rate and exposure metrics.
- **Portfolio Risk Distribution:** Out of **948 clean loans**, **348 loans (\$6.65M exposure)** fall into the **High Risk** tier, **470 loans (\$8.86M exposure)** into **Medium Risk**, and **130 loans (\$2.36M exposure)** into **Low Risk**.
