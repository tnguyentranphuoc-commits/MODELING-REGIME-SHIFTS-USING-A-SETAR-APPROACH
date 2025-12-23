### SETAR MODELING PIPELINE FOR VIETNAM STOCK INDEX (VNI)
# ─────────────────────────────────────────────────────────────
# Purpose: Model nonlinear regime shifts in VNI using a SETAR(p) process
# Model Type: Univariate Self-Exciting Threshold Autoregressive (SETAR)
# Required Packages
# ─────────────────────────────────────────────────────────────

library(quantmod)
library(tsDyn)
library(stats)
library(nonlinearTseries)
library(datasets)
library(NTS)
library(haven)
library(xts)
library(pastecs)

# ─────────────────────────────────────────────────────────────
# STEP 1: DATA IMPORT AND CLEANING
# ─────────────────────────────────────────────────────────────

# Import data from Stata (.dta) file
data <- read_dta("/Users/thieu/Desktop/stock01.dta")

# Remove missing observations
data_clean <- na.omit(data)

# Format date column (if available)
data_clean$date <- as.Date(data_clean$date)

# ─────────────────────────────────────────────────────────────
# STEP 2: DECLARE TIME SERIES OBJECT
# ─────────────────────────────────────────────────────────────

# Convert VNI to a time series object
vni_ts <- ts(data_clean$VNI)  

# ─────────────────────────────────────────────────────────────
# STEP 3: DESCRIPTIVE STATISTICS AND INITIAL VISUALIZATION
# ─────────────────────────────────────────────────────────────

# Summary statistics
stat.desc(data_clean$VNI, norm = TRUE)

# Visual inspection of raw VNI series
plot(vni_ts, main = "VNI Time Series", ylab = "VNI", xlab = "Time")

# ─────────────────────────────────────────────────────────────
# STEP 4: NONLINEARITY DIAGNOSTICS
# ─────────────────────────────────────────────────────────────

# 4.1 Lagged scatterplots to visually check nonlinear patterns
par(mfrow = c(2, 2))  # 4 plots per window
for (i in 1:4) {
  scatter.smooth(Lag(vni_ts, i), vni_ts, 
                 span = 2/3, degree = 1,
                 family = "symmetric", evaluation = 50,
                 xlab = paste0("Lag t-", i), ylab = "VNI")
}

# 4.2 BDS Test for chaos/nonlinearity
bds_test_VNI <- bds.test(vni_ts)
print(bds_test_VNI)  # Expect strong rejection of i.i.d → Nonlinearity present

# ─────────────────────────────────────────────────────────────
# STEP 5: PARAMETER SELECTION FOR SETAR
# ─────────────────────────────────────────────────────────────

# 5.1 Grid search: threshold delay (d) and autoregressive lag (p)
for (d in 1:5) {
  for (p in 1:5) {
    test_result <- thr.test(vni_ts, p = p, d = d)
    cat("p = ", p, " d = ", d, 
        " | F-ratio = ", test_result$F.ratio, 
        " | p-value = ", test_result$p.value, "\n")
  }
}

# 5.2 Embedding dimension via Average Mutual Information (AMI)
mutualInformation(vni_ts)  # Suggests m ≈ 5

# ─────────────────────────────────────────────────────────────
# STEP 6: AUTOMATED SETAR MODEL SELECTION (AIC-Based)
# ─────────────────────────────────────────────────────────────

select_setar_result <- selectSETAR(
  vni_ts,
  m = 5,
  thDelay = 0:2,
  trim = 0.15,
  include = "const",
  criterion = "AIC",
  trace = TRUE
)

# Display optimal SETAR configuration
cat("Optimal SETAR Parameters:\n")
print(select_setar_result$bests)

# ─────────────────────────────────────────────────────────────
# STEP 7: MODEL ESTIMATION
# ─────────────────────────────────────────────────────────────

# Extract optimal values
best_threshold <- select_setar_result$bests["th"]
best_thDelay   <- select_setar_result$bests["thDelay"]
best_lags      <- as.numeric(select_setar_result$bests[c("mL", "mH")])

# Fit SETAR model based on extracted best parameters
setar_VNI <- setar(
  vni_ts,
  m = max(best_lags),
  mL = best_lags[1],
  mH = best_lags[2],
  thDelay = best_thDelay,
  th = best_threshold,
  include = "const"
)

# Model summary
summary(setar_VNI)
coefficients(setar_VNI)

# ─────────────────────────────────────────────────────────────
# STEP 8: REGIME IDENTIFICATION & RESIDUAL DIAGNOSTICS
# ─────────────────────────────────────────────────────────────

# Regime assignment visualization
plot(regime(setar_VNI), main = "Regime Classification Over Time")

# Extract residuals (account for initial lags and delay)
residuals <- residuals(setar_VNI)
residuals <- residuals[(max(best_lags) + best_thDelay + 1):length(residuals)]

# Plot residuals
plot(residuals, type = "l", main = "Residuals of SETAR Model")

# ─────────────────────────────────────────────────────────────
# STEP 9: FORECASTING
# ─────────────────────────────────────────────────────────────

forecast_VNI <- predict(setar_VNI, n.ahead = 36)
plot(forecast_VNI, main = "SETAR Forecast: 36 Future Steps", ylab = "VNI Forecast")

# ─────────────────────────────────────────────────────────────
# END OF PIPELINE
# This workflow completes the univariate SETAR modeling process.
# Key applications: nonlinear forecasting, regime-based risk monitoring.
