# Load required libraries
library(tidyverse)

# 1. Load raw price series and clean panel dataset
reit_prices <- read_csv("raw_uk_reit_prices.csv", show_col_types = FALSE)
panel_data  <- read_csv("clean_reit_panel_data.csv", show_col_types = FALSE)

# 2. Chart 1: Cumulative Rebased Sector Price Indices (Jan 2021 = 100)
indexed_sectors <- reit_prices %>%
  arrange(Date) %>%
  mutate(across(c(LAND, BLND, DLN, SGRO, BBOX, UTG), ~ (.x / first(.x)) * 100)) %>%
  mutate(
    Office_Mixed    = (LAND + BLND + DLN) / 3,
    Logistics       = (SGRO + BBOX) / 2,
    Student_Housing = UTG
  ) %>%
  select(Date, Office_Mixed, Logistics, Student_Housing) %>%
  pivot_longer(-Date, names_to = "Sector", values_to = "Index_Value")

chart1 <- ggplot(indexed_sectors, aes(x = Date, y = Index_Value, color = Sector)) +
  geom_line(linewidth = 1.1) +
  geom_vline(xintercept = as.Date("2022-01-01"), linetype = "dashed", color = "grey30") +
  annotate("text", x = as.Date("2022-03-01"), y = 135, label = "BoE Tightening Cycle Begins →",
           hjust = 0, size = 3.5, color = "grey20") +
  labs(
    title    = "UK Listed REIT Sector Performance Across Monetary Policy Regimes (2021–2026)",
    subtitle = "Equal-weighted sector price indices rebased to Jan 2021 = 100",
    x        = NULL,
    y        = "Price Index (Jan 2021 = 100)",
    color    = "Property Sector",
    caption  = "Source: Yahoo Finance & Bank of England / FRED data."
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "bottom",
    plot.title      = element_text(face = "bold")
  )

ggsave("chart1_sector_performance_2021_2026.png", chart1, width = 9, height = 5.5, dpi = 300)

# 3. Chart 2: Mean Monthly Returns by Sector and Monetary Policy Regime
regime_summary <- panel_data %>%
  group_by(sector, regime) %>%
  summarise(
    mean_ret = mean(return, na.rm = TRUE),
    se_ret   = sd(return, na.rm = TRUE) / sqrt(n()),
    .groups  = "drop"
  ) %>%
  mutate(
    regime = recode(regime,
                    "Low_Rate_2021"    = "2021 Low-Rate Regime",
                    "Tightening_Cycle" = "2022–2026 Tightening Cycle"
    )
  )

chart2 <- ggplot(regime_summary, aes(x = sector, y = mean_ret, fill = regime)) +
  geom_col(position = position_dodge(width = 0.7), width = 0.6) +
  geom_errorbar(
    aes(ymin = mean_ret - se_ret, ymax = mean_ret + se_ret),
    position = position_dodge(width = 0.7),
    width    = 0.2
  ) +
  geom_hline(yintercept = 0, color = "black", linewidth = 0.5) +
  labs(
    title    = "The Regime Reversal: Monthly UK REIT Returns Before vs. After 2022",
    subtitle = "Mean monthly log return (%) with ±1 standard error bars",
    x        = "Commercial Real Estate Sector",
    y        = "Average Monthly Return (%)",
    fill     = "Monetary Policy Regime",
    caption  = "Source: Author's calculations using FTSE-listed REITs (LAND, BLND, DLN, SGRO, BBOX, UTG)."
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "bottom",
    plot.title      = element_text(face = "bold")
  )

ggsave("chart2_regime_reversal_returns.png", chart2, width = 8.5, height = 5, dpi = 300)
