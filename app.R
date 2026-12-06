library(shiny)
library(tidyverse)

# --- SECTION 1: Load Your Clean Data ---
reit_prices <- read_csv("raw_uk_reit_prices.csv", show_col_types = FALSE)
panel_data  <- read_csv("clean_reit_panel_data.csv", show_col_types = FALSE)


# --- SECTION 2: Build the User Interface (What the User Sees) ---
ui <- fluidPage(
  titlePanel("UK Listed REITs & Monetary Policy Regimes (2021–2026)"),
  
  sidebarLayout(
    # Left sidebar with interactive controls
    sidebarPanel(
      helpText("Explore how FTSE-listed commercial real estate sectors reacted to UK 10-Year Gilt yield shocks."),
      
      checkboxGroupInput(
        inputId  = "selected_sectors",
        label    = "Select Property Sectors:",
        choices  = c("Office_Mixed", "Logistics", "Student_Housing"),
        selected = c("Office_Mixed", "Logistics", "Student_Housing")
      ),
      
      selectInput(
        inputId  = "selected_regime",
        label    = "Monetary Policy Regime:",
        choices  = c("All Periods (2021–2026)" = "All",
                     "2021 Low-Rate Regime"     = "Low_Rate_2021",
                     "2022–2026 Tightening"     = "Tightening_Cycle"),
        selected = "All"
      ),
      
      hr(),
      strong("Key Empirical Finding:"),
      p("REITs earned positive monthly returns across all sectors in 2021, then swung negative (-2.21%/mo regime shift, p = 0.012) during the tightening cycle.")
    ),
    
    # Right main area with 3 interactive tabs
    mainPanel(
      tabsetPanel(
        tabPanel("1. Cumulative Price Index", plotOutput("index_plot", height = "420px")),
        tabPanel("2. Rate Shock Sensitivity", plotOutput("scatter_plot", height = "420px")),
        tabPanel("3. Live Regression Output", verbatimTextOutput("reg_output"))
      )
    )
  )
)


# --- SECTION 3: Build the Server Logic (What R Calculates Behind the Scenes) ---
server <- function(input, output) {
  
  # Automatically filter data whenever the user clicks a checkbox or dropdown
  filtered_data <- reactive({
    df <- panel_data %>% filter(sector %in% input$selected_sectors)
    if (input$selected_regime != "All") {
      df <- df %>% filter(regime == input$selected_regime)
    }
    df
  })
  
  # Tab 1 Plot: Rebased Sector Price Index
  output$index_plot <- renderPlot({
    indexed <- reit_prices %>%
      arrange(Date) %>%
      mutate(across(c(LAND, BLND, DLN, SGRO, BBOX, UTG), ~ (.x / first(.x)) * 100)) %>%
      mutate(
        Office_Mixed    = (LAND + BLND + DLN) / 3,
        Logistics       = (SGRO + BBOX) / 2,
        Student_Housing = UTG
      ) %>%
      select(Date, Office_Mixed, Logistics, Student_Housing) %>%
      pivot_longer(-Date, names_to = "Sector", values_to = "Index") %>%
      filter(Sector %in% input$selected_sectors)
    
    ggplot(indexed, aes(x = Date, y = Index, color = Sector)) +
      geom_line(linewidth = 1.2) +
      geom_vline(xintercept = as.Date("2022-01-01"), linetype = "dashed", color = "grey40") +
      labs(y = "Price Index (Jan 2021 = 100)", x = NULL, color = "Sector") +
      theme_minimal(base_size = 14) +
      theme(legend.position = "bottom")
  })
  
  # Tab 2 Plot: Return vs. Gilt Yield Change + OLS Trendline
  output$scatter_plot <- renderPlot({
    ggplot(filtered_data(), aes(x = yield_change, y = return, color = sector)) +
      geom_point(alpha = 0.6, size = 2.5) +
      geom_smooth(method = "lm", se = TRUE, linewidth = 1.1) +
      geom_hline(yintercept = 0, linetype = "dotted") +
      geom_vline(xintercept = 0, linetype = "dotted") +
      labs(
        x = "Monthly Change in UK 10-Year Gilt Yield (Percentage Points)",
        y = "Monthly REIT Return (%)",
        color = "Sector"
      ) +
      theme_minimal(base_size = 14) +
      theme(legend.position = "bottom")
  })
  
  # Tab 3 Output: Live OLS Regression Summary
  output$reg_output <- renderPrint({
    model <- lm(return ~ yield_change + FTSE_ret, data = filtered_data())
    summary(model)
  })
}


# --- SECTION 4: Launch the App ---
shinyApp(ui = ui, server = server)
