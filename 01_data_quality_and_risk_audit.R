df <- read.csv("raw_loan_portfolio.csv", stringsAsFactors = FALSE)

cat("=== 1. INITIAL DATA QUALITY AUDIT ===\n")
cat("Total Raw Rows:", nrow(df), "\n")
cat("Exact Duplicate Rows:", sum(duplicated(df)), "\n")
cat("Duplicate Loan IDs:", sum(duplicated(df$loan_id)), "\n")
print(colSums(is.na(df)))

invalid_age <- sum(df$customer_age < 18 | df$customer_age > 100, na.rm = TRUE)
invalid_loan <- sum(df$loan_amount <= 0, na.rm = TRUE)
invalid_score <- sum(df$credit_score < 300 | df$credit_score > 850, na.rm = TRUE)
invalid_rate <- sum(df$interest_rate <= 0 | df$interest_rate > 40, na.rm = TRUE)

cat("\nRule-Based Anomalies Detected:\n")
cat("- Invalid Age (<18 or >100):", invalid_age, "\n")
cat("- Invalid Loan Amount (<=0):", invalid_loan, "\n")
cat("- Invalid Credit Score (<300 or >850):", invalid_score, "\n")
cat("- Invalid Interest Rate (<=0 or >40%):", invalid_rate, "\n")

Q1 <- quantile(df$annual_income, 0.25, na.rm = TRUE)
Q3 <- quantile(df$annual_income, 0.75, na.rm = TRUE)
IQR_val <- Q3 - Q1
upper_bound <- Q3 + 1.5 * IQR_val
cat("- Statistical Income Outliers (> Q3 + 1.5*IQR):", sum(df$annual_income > upper_bound, na.rm = TRUE), "\n")

cat("\n=== 2. DATA CLEANING & STANDARDIZATION ===\n")
clean_df <- df[!duplicated(df$loan_id), ]
clean_df$loan_grade <- toupper(trimws(clean_df$loan_grade))

clean_df <- subset(clean_df,
                   !is.na(loan_amount) & loan_amount > 0 &
                     !is.na(credit_score) & credit_score >= 300 & credit_score <= 850 &
                     interest_rate > 0 & interest_rate <= 40)

clean_df$customer_age[is.na(clean_df$customer_age) | clean_df$customer_age < 18 | clean_df$customer_age > 100] <- median(clean_df$customer_age, na.rm = TRUE)
clean_df$loan_grade[is.na(clean_df$loan_grade) | clean_df$loan_grade == ""] <- "C"

clean_df$lti_ratio <- round(clean_df$loan_amount / clean_df$annual_income, 3)
clean_df$risk_tier <- ifelse(clean_df$credit_score >= 720 & clean_df$dti_ratio < 20, "Low Risk",
                             ifelse(clean_df$credit_score >= 640, "Medium Risk", "High Risk"))

cat("Clean Rows Ready for SQL & Power BI:", nrow(clean_df), "\n")

cat("\n=== 3. CREDIT RISK SUMMARY BY GRADE ===\n")
risk_summary <- aggregate(cbind(loan_amount, interest_rate, dti_ratio) ~ loan_grade, data = clean_df, FUN = mean)
print(risk_summary)

write.csv(clean_df, "clean_loan_portfolio.csv", row.names = FALSE)
cat("\nExported clean_loan_portfolio.csv successfully!\n")
