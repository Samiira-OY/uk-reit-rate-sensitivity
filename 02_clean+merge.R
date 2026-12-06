# Load required libraries
library(tidyverse)
library(lubridate)

# 1. Load raw market and macroeconomic datasets
reit_prices <- read_csv("raw_uk_reit_prices.csv", show_col_types = FALSE)
gilt_yields <- read_csv("raw_uk_10y_gilt_yields.csv", show_col_types = FALSE)
uk_cpi      <- read_csv("raw_uk_cpi_inflation.csv", show_col_types = FALSE)

# 2. Compute monthly logarithmic percentage returns and yield changes
reit_returns <- reit_prices %>%
  arrange(Date) %>%
  mutate(
    LAND_ret = (log(LAND) - log(lag(LAND))) * 100,
    BLND_ret = (log(BLND) - log(lag(BLND))) * 100,
    DLN_ret  = (log(DLN)  - log(lag(DLN)))  * 100,
    SGRO_ret = (log(SGRO) - log(lag(SGRO))) * 100,
    BBOX_ret = (log(BBOX) - log(lag(BBOX))) * 100,
    UTG_ret  = (log(UTG)  - log(lag(UTG)))  * 100,
    FTSE_ret = (log(FTSE) - log(lag(FTSE))) * 100
  ) %>%
  select(Date, ends_with("_ret"))

gilt_changes <- gilt_yields %>%
  arrange(Date) %>%
  mutate(yield_change = gilt_10y - lag(gilt_10y))

cpi_changes <- uk_cpi %>%
  arrange(Date) %>%
  mutate(inflation = (log(cpi) - log(lag(cpi))) * 100)

# 3. Merge series and reshape into long firm-month panel (N = 414)
merged_wide <- reit_returns %>%
  inner_join(gilt_changes, by = "Date") %>%
  left_join(cpi_changes, by = "Date") %>%
  filter(!is.na(LAND_ret) & !is.na(yield_change))

panel_data <- merged_wide %>%
  pivot_longer(
    cols      = c(LAND_ret, BLND_ret, DLN_ret, SGRO_ret, BBOX_ret, UTG_ret),
    names_to  = "REIT",
    values_to = "return"
  ) %>%
  mutate(
    REIT   = str_remove(REIT, "_ret"),
    sector = case_when(
      REIT %in% c("LAND", "BLND", "DLN") ~ "Office_Mixed",
      REIT %in% c("SGRO", "BBOX")        ~ "Logistics",
      REIT == "UTG"                      ~ "Student_Housing"
    ),
    regime = ifelse(Date >= "2022-01-01", "Tightening_Cycle", "Low_Rate_2021")
  )

write_csv(panel_data, "clean_reit_panel_data.csv")
