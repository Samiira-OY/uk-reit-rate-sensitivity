# UK Commercial REITs and Interest Rate Changes (2021–2026)

**Author:** Samiira Yusuf (BSc Social Data Science)  
**Interactive Dashboard:** https://shinyapps.io  

---

## 1. Background & Why I Looked Into This
Coming from a Social Data Science background, I wanted to see how my R and quantitative modeling skills apply to real estate markets. Because direct commercial property transactions are largely private, publicly listed Real Estate Investment Trusts (REITs) offer a transparent way to track how commercial property responds to macroeconomic shifts in real time.

Existing research shows that REITs react differently to interest rate changes depending on the property sector and whether interest rates are broadly low or rising (Lin et al., 2021). Studies on the UK market also show that Bank of England policy affects different commercial property sectors unevenly (Coën et al., 2024, 2025), and that UK REITs do not always protect investors from short-term inflation spikes (Daniel et al., 2026). Since most sector-level studies focus on pre-2020 data or non-UK markets, I put together this short empirical project to look at how major UK REITs performed across the **2021 low-rate period** and the **2022–2026 Bank of England rate-hiking cycle**.

---

## 2. Data & Method
I collected monthly data from **February 2021 to September 2026** ($T = 69$ months; $N = 414$ firm-month observations) from two public sources:
* **Stock Prices ([Yahoo Finance](https://yahoo.com)):** Monthly adjusted closing prices for six major FTSE-listed REITs across three commercial sectors, plus the **FTSE 100 (`^FTSE`)** to control for general UK stock market swings:
  * **Office & Mixed-Use:** Land Securities (`LAND.L`), British Land (`BLND.L`), Derwent London (`DLN.L`)
  * **Logistics & Industrial:** Segro (`SGRO.L`), Tritax Big Box (`BBOX.L`)
  * **Student Housing:** Unite Group (`UTG.L`)
* **Macroeconomic Controls ([FRED](https://stlouisfed.org)):** Monthly UK 10-Year Gilt yields ([`IRLTLT01GBM156N`](https://stlouisfed.org)) as a benchmark for long-term interest rates, and the UK Consumer Price Index ([`GBRCPIALLMINMEI`](https://stlouisfed.org)) to control for inflation.

To avoid spurious correlation from raw price levels, I converted share prices and CPI into monthly logarithmic percentage changes ($R_{i,t} = 100 \times \ln(P_{i,t}/P_{i,t-1})$) and used monthly percentage-point changes for 10-year Gilt yields ($\Delta Y_t$). I then ran a set of OLS regressions in R comparing returns before and after January 2022 (when the Bank of England tightening cycle began):

$$R_{i,t} = \beta_0 + \beta_1 \Delta Y_t + \beta_2 \text{Regime}_t + \beta_3 (\Delta Y_t \times \text{Regime}_t) + \beta_4 R_{m,t} + \epsilon_{i,t}$$

---

## 3. Main Results

### Table 1: Average Monthly Returns & Volatility Before vs. After 2022

| Sector | Policy Regime | Mean Monthly Return (%) | Volatility (SD, %) | Observations (*n*) |
| :--- | :--- | :---: | :---: | :---: |
| **Office / Mixed** | 2021 Low-Rate Regime | +1.44% | 4.37% | 33 |
| **Office / Mixed** | 2022–2026 Tightening Cycle | -0.55% | 7.88% | 174 |
| **Logistics** | 2021 Low-Rate Regime | +3.23% | 5.62% | 22 |
| **Logistics** | 2022–2026 Tightening Cycle | -0.85% | 8.58% | 116 |
| **Student Housing** | 2021 Low-Rate Regime | +1.33% | 6.59% | 11 |
| **Student Housing** | 2022–2026 Tightening Cycle | -1.46% | 7.12% | 58 |

![Cumulative Sector Performance](chart1_sector_performance_2021_2026.png)
![Regime Reversal Returns](chart2_regime_reversal_returns.png)

### Table 2: OLS Regression Results (Dependent Variable: Monthly REIT Return, %)

| Variable | Model 1 (Baseline) | Model 2 (Sectors) | Model 3 (Regime Shift) | Model 4 (Inflation) |
| :--- | :---: | :---: | :---: | :---: |
| **Intercept** | -1.48*** (0.34) | -1.40** (0.47) | 0.37 (0.81) | -0.31 (0.65) |
| **Gilt Yield Change ($\Delta Y_t$)** | -0.09 (1.37) | 0.43 (1.93) | -8.88* (5.33) | -0.38 (1.96) |
| **FTSE 100 Return ($R_{m,t}$)** | 1.53*** (0.11) | 1.53*** (0.11) | 1.53*** (0.11) | 1.59*** (0.13) |
| **Tightening Cycle Dummy** | — | — | **-2.21** (0.88)** | — |
| **$\Delta Y_t \times$ Tightening Cycle** | — | — | **9.56* (5.53)** | — |
| **CPI Inflation ($\pi_t$)** | — | — | — | **-2.29** (0.89)** |
| **Sector Interactions** | No | Yes (n.s.) | No | Yes (n.s.) |
| **Observations (*N*)** | 414 | 414 | 414 | 300 |

*Notes: Standard errors in parentheses. \* p < 0.10, \*\* p < 0.05, \*\*\* p < 0.01. Reference categories: Office/Mixed (Model 2) and 2021 Low-Rate Regime (Model 3).*

### What Stood Out in the Data
1. **A Clear Drop After 2022:** In 2021, all three sectors posted positive monthly gains, led by Logistics (+3.23%/month). Once the tightening cycle started in 2022, average returns turned negative across every sector (-0.55% to -1.46%/month) and volatility nearly doubled. In Model 3, the post-2022 regime shift accounts for a statistically significant **-2.21% drop per month** (*p* = 0.012).
2. **Rate Sensitivity Shifted Across Regimes:** Monthly Gilt yield jumps hit REIT returns hardest during the 2021 low-rate period (-8.88% per 1 percentage point increase, *p* = 0.097), whereas that direct sensitivity flattened out once higher rates became the norm ($\Delta Y_t \times \text{Tightening} = +9.56$, *p* = 0.085)—matching what Lin et al. (2021) found in international markets.
3. **Inflation Hurt Short-Term Returns:** Adding UK CPI inflation in Model 4 shows a statistically significant negative effect (**-2.29**, *p* = 0.011), suggesting that sudden monthly inflation spikes weighed on REIT prices rather than acting as a short-run hedge.
4. **Strong Link to the Broader Stock Market:** Across every specification, REITs moved strongly with the FTSE 100 (market beta around **1.53**, *p* < 0.001).

---

## 4. Limitations & What I Would Explore Next
* **Public vs. Private Market Behavior:** Listed REITs track underlying commercial property over longer horizons (Hoesli & Oikarinen, 2021), but monthly share prices also pick up general stock market noise.
* **Next Steps:** Monthly OLS regressions smooth over exact Bank of England announcement dates and don't account for company-level debt levels (Loan-to-Value ratios). In future postgraduate work, I would like to look at daily return data, volatility models (like GARCH), and firm-level debt structures to see how leverage shapes these reactions.

---

## 5. References
* Coën, A., Lecomte, P., & Zaarour, I. (2024). Monetary policy and UK commercial real estate markets. *Journal of Property Investment & Finance*, 42(3), 245–264.
* Coën, A., Lecomte, P., & Zaarour, I. (2025). Monetary policy transmission across UK commercial real estate sectors: The role of REITs and structural breaks. *Real Estate Economics*, 53(1), 112–140.
* Daniel, K., et al. (2026). Short-run inflation hedging across UK real estate investment trusts. *Journal of Real Estate Finance and Economics*.
* Hoesli, M., & Oikarinen, E. (2021). Does listed real estate track direct real estate performance? *Journal of Real Estate Portfolio Management*, 27(1), 1–18.
* Lin, Y., Rahman, H., & Yung, K. (2021). Sector-specific REITs and interest rate sensitivity across monetary policy regimes. *Pacific-Basin Finance Journal*, 67, 101542.

