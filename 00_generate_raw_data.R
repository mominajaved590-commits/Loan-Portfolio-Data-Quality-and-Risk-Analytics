# Set working directory
set.seed(42)
n <- 1000

raw_loans <- data.frame(
  loan_id = sprintf("LN-%04d", 1:n),
  customer_age = sample(c(22:68, 15, 135, NA), n, replace = TRUE, prob = c(rep(0.02, 47), 0.01, 0.01, 0.04)),
  annual_income = round(rlnorm(n, meanlog = 10.8, sdlog = 0.5), 0),
  loan_amount = sample(c(seq(2000, 35000, by = 500), -5000, 0, NA), n, replace = TRUE),
  interest_rate = round(runif(n, 5.5, 24.5), 2),
  credit_score = sample(c(520:820, 150, 999, NA), n, replace = TRUE),
  loan_grade = sample(c("A", "B", "C", "D", "E", "a", "B ", NA), n, replace = TRUE, prob = c(0.25, 0.30, 0.20, 0.12, 0.05, 0.03, 0.03, 0.02)),
  dti_ratio = round(runif(n, 4, 48), 2),
  loan_status = sample(c("Fully Paid", "Charged Off", "Current"), n, replace = TRUE, prob = c(0.62, 0.16, 0.22)),
  issue_month = sample(c("2026-01", "2026-02", "2026-03", "2026-04", "2026-05", "2026-06"), n, replace = TRUE)
)

# Inject 25 duplicate rows and extreme outliers to simulate real pipeline issues
duplicates <- raw_loans[sample(1:n, 25), ]
raw_loans <- rbind(raw_loans, duplicates)
raw_loans$interest_rate[c(12, 88, 304)] <- c(89.5, -3.2, 112.0)

write.csv(raw_loans, "raw_loan_portfolio.csv", row.names = FALSE)
cat("Saved raw_loan_portfolio.csv with", nrow(raw_loans), "rows!\n")
