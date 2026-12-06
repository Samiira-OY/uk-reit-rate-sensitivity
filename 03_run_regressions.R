# Load required libraries
library(tidyverse)

# 1. Load clean panel dataset and set reference categories
panel_data <- read_csv("clean_reit_panel_data.csv", show_col_types = FALSE) %>%
  mutate(
    sector = factor(sector, levels = c("Office_Mixed", "Logistics", "Student_Housing")),
    regime = factor(regime, levels = c("Low_Rate_2021", "Tightening_Cycle"))
  )

# 2. Descriptive summary statistics by sector and monetary policy regime
summary_stats <- panel_data %>%
  group_by(sector, regime) %>%
  summarise(
    avg_monthly_return = round(mean(return, na.rm = TRUE), 2),
    volatility_sd      = round(sd(return, na.rm = TRUE), 2),
    observations       = n(),
    .groups            = "drop"
  )

print(summary_stats)

# 3. Estimate panel OLS regression models
m1_baseline  <- lm(return ~ yield_change + FTSE_ret, data = panel_data)
m2_sector    <- lm(return ~ yield_change * sector + FTSE_ret, data = panel_data)
m3_regime    <- lm(return ~ yield_change * regime + FTSE_ret, data = panel_data)
m4_inflation <- lm(return ~ yield_change * sector + FTSE_ret + inflation, data = panel_data)

# 4. Output model summaries
summary(m1_baseline)
summary(m2_sector)
summary(m3_regime)
summary(m4_inflation)
