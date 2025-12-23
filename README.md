# MODELING REGIME SHIFTS USING A SETAR APPROACH

🛠️ **Tech Stack**: R (tsDyn, nonlinearTseries, haven)

---

## (i). Overview

This project explores how **regime shifts** influence the **Vietnam Stock Index (VNI)** using a **Self-Exciting Threshold Autoregressive (SETAR)** model. Unlike linear autoregressive frameworks, SETAR captures **nonlinear dynamics** by separating the time series into regimes based on an internal threshold variable—typically a lag of the series itself.

The model highlights how Vietnam's stock market behavior responds differently in high vs low regimes, reflecting varying degrees of volatility, persistence, and structural asymmetry. This approach is well-suited to **regime-switching behavior** often observed in emerging financial markets.

---

## (ii). Data & Preliminary Analysis

- **Source**: VNI daily returns from [https://vn.investing.com](https://vn.investing.com)
- **Sample Size**: 244 observations (cleaned, no missing/nulls)

### 📊 Summary Statistics:
- **Mean** = 0.0087 | **SD** = 0.0866 | **Skewness** ≈ 0  
- **Kurtosis** = 2.03 (moderate tails)  
- **Normality** rejected (W = 0.9577, p < 0.001)  
- Highlights volatility clustering & non-normality

### 📉 Visual & Statistical Nonlinearity:
- **Lagged scatter plots** suggest **nonlinear patterns**
- **BDS Test** (various epsilons & dimensions) → **strong nonlinearity**
- Motivates threshold-based modeling (e.g., SETAR)

---

## (iii). Nonlinearity Diagnostics

### ✅ Stationarity Confirmed
- Both **ADF** and **PP tests** reject null of unit root at 1%:
  - → Return series is **stationary** (I(0))

### 📏 Threshold Selection
- Grid-search across `(p, d)` combinations  
- Best model: **p = 4**, **d = 3** → F-ratio = 2.453, **p = 0.035**

### 📐 Embedding Dimension:
- Average Mutual Information (AMI) suggests:  
  → **Embedding dimension m = 5**

---

## (iv). SETAR Modeling Pipeline

```text
Stage 1: Descriptive Statistics and Nonlinearity Check  
→ Stage 2: Stationarity Testing (ADF, PP)  
→ Stage 3: BDS Test for Chaos  
→ Stage 4: Lag & Threshold Selection (p, d, m)  
→ Stage 5: Automatic SETAR Estimation (AIC-based)  
→ Stage 6: Residual Diagnostics  
→ Stage 7: Regime Plotting & Residual Analysis  
→ Stage 8: Forecasting (36-period horizon)
```

### ⚙️ Final Model Parameters:
- **Threshold delay** = 0  
- **Threshold value** = 0.04579  
- **Low regime (mL)** = 1  
- **High regime (mH)** = 4  
- **AIC** = -1236

---

## (v). Key Findings & Regime Interpretation

### 🔽 Low Regime (75% of data)
- Mild autoregressive structure  
- φ₁ = 0.1799 (p = 0.054)  
- Intercept insignificant  
→ Low volatility, weak memory

### 🔼 High Regime (25% of data)
- Strong persistence:
  - φ₁ = 0.969 (**p < 0.001**)
  - φ₄ = 0.321 (**p < 0.05**)
- Sharp negative shift in constant term: -0.0787 (**p < 0.001**)  
→ Market in high-volatility stress regime

### 📉 Forecast:
- Short-term dip then stabilization in returns  
→ SETAR captures **mean-reversion** in turbulent regimes

---

## (vi). Forecasting & Risk Implications

- The model highlights **regime-dependent dynamics**:
  - Sharp divergence in behavior based on endogenous threshold
- Forecasting in nonlinear frameworks offers more accurate **crisis modeling**
- Practical use cases:
  - **Regime-based investment strategies**
  - **Tail-risk management**
  - **Early warning signals for market shifts**

---

## (vii). Repository Contents

- `R Script.R`: Full modeling pipeline using `tsDyn`
- `Dataset.dta`: Cleaned VNI time series return data
- `Methods and Results.pdf`: Methodology and empirical outputs
- `README.md`: Project documentation
---
