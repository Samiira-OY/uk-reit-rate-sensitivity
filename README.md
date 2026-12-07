
# Interest Rate Sensitivity Across UK Commercial Real Estate Sectors (2021–2026)

An empirical data science project examining how FTSE-listed UK Real Estate Investment Trusts (REITs) across **Office & Mixed-Use** (`LAND.L`, `BLND.L`, `DLN.L`), **Logistics & Industrial** (`SGRO.L`, `BBOX.L`), and **Student Accommodation** (`UTG.L`) responded to Bank of England monetary policy regimes, 10-year Gilt yield shocks, and UK CPI inflation between February 2021 and September 2026.

* **Live Interactive R Shiny Dashboard:** https://samiirayusuf.shinyapps.io/uk-reit-rate-explorer/
* **Full Empirical Research Note & References:** [`RESEARCH_NOTE.md`](RESEARCH_NOTE.md)

## Key Empirical Findings
1. **Statistically Significant Policy Regime Reversal:** Entering the 2022–2026 monetary tightening cycle reduced average UK REIT returns by **-2.21% per month** (*p* = 0.012) after controlling for broad UK equity market movements (`FTSE 100` beta ≈ 1.53).
2. **Regime-Dependent Interest Rate Sensitivity:** Direct sensitivity to 10-year Gilt yield shocks was sharpest during the 2021 low-rate regime (-8.88% per 1pp yield rise, *p* = 0.097) and flattened once higher rates became entrenched.
3. **Short-Run Inflation Erosion:** Controlling for UK CPI confirms that unexpected monthly inflation shocks significantly eroded listed property returns (**-2.29%**, *p* = 0.011).

## Visualizations

### Cumulative Sector Price Performance (Jan 2021 = 100)
![Sector Performance 2021-2026](chart1_sector_performance_2021_2026.png)

### Average Monthly Returns Before vs. After the 2022 Tightening Cycle
![Regime Reversal Returns](chart2_regime_reversal_returns.png)

## Repository Structure
* `01_download_data.R` — Retrieves monthly FTSE REIT prices ([Yahoo Finance](https://yahoo.com)), UK 10Y Gilt yields ([FRED: IRLTLT01GBM156N](https://stlouisfed.org)), and UK CPI ([FRED: GBRCPIALLMINMEI](https://stlouisfed.org)).
* `02_clean_and_merge.R` — Computes logarithmic returns, yield changes, and constructs the 414-observation sector-regime panel (`clean_reit_panel_data.csv`).
* `03_run_regressions.R` — Estimates baseline, sector-interaction, regime-shift, and inflation-controlled OLS models.
* `04_make_charts.R` — Generates publication-ready `ggplot2` visualizations.
* `uk-reit-rate-explorer/app.R` — Interactive R Shiny application deployed at [https://shinyapps.io](https://shinyapps.io).
