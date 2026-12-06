# Load required libraries
library(quantmod)
library(tidyverse)
library(lubridate)

# 1. Download monthly adjusted closing prices for FTSE-listed UK REITs & FTSE 100 (2021-2026)
tickers <- c("LAND.L", "BLND.L", "DLN.L", "SGRO.L", "BBOX.L", "UTG.L", "^FTSE")
getSymbols(tickers, src = "yahoo", from = "2021-01-01", to = "2026-12-01", periodicity = "monthly")

reit_prices <- data.frame(
  Date = floor_date(index(LAND.L), "month"),
  LAND = as.numeric(Ad(LAND.L)),
  BLND = as.numeric(Ad(BLND.L)),
  DLN  = as.numeric(Ad(DLN.L)),
  SGRO = as.numeric(Ad(SGRO.L)),
  BBOX = as.numeric(Ad(BBOX.L)),
  UTG  = as.numeric(Ad(UTG.L)),
  FTSE = as.numeric(Ad(FTSE))
)

write_csv(reit_prices, "raw_uk_reit_prices.csv")

# 2. Download monthly UK 10-Year Gilt Yield from FRED
getSymbols("IRLTLT01GBM156N", src = "FRED")

gilt_yields <- data.frame(
  Date     = floor_date(index(IRLTLT01GBM156N), "month"),
  gilt_10y = as.numeric(IRLTLT01GBM156N)
) %>%
  filter(Date >= "2021-01-01" & Date <= "2026-12-01")

write_csv(gilt_yields, "raw_uk_10y_gilt_yields.csv")

# 3. Download monthly UK Consumer Price Index (CPI) from FRED
getSymbols("GBRCPIALLMINMEI", src = "FRED")

uk_cpi <- data.frame(
  Date = floor_date(index(GBRCPIALLMINMEI), "month"),
  cpi  = as.numeric(GBRCPIALLMINMEI)
) %>%
  filter(Date >= "2021-01-01" & Date <= "2026-12-01")

write_csv(uk_cpi, "raw_uk_cpi_inflation.csv")
