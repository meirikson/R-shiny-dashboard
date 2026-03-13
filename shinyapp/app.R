library(shiny)
library(bslib)
library(tidyverse)


regions <- c(
  "Africa",
  "Asia",
  "Europe",
  "North America",
  "Oceania",
  "South America"
)

education_df <- read_csv("processed_global_education.csv")

# Define UI for app that displays world educational data
ui <- page_sidebar(
  # App title ----
  title = "World Education",
  # Sidebar panel for inputs
  sidebar = sidebar(
    # Input: check boxs for regions
    checkboxGroupInput(
      inputId = "region_checkbox",
      label = "Regions",
      choices = regions,
      selected = regions,
    ),
  ),
  # Output: Table
  tableOutput("filtered_table")
)

# Define server logic required to draw a histogram ----
server <- function(input, output, session) {
  
  filtered_ed_df <- reactive({
    education_df |>
      filter(Region %in% input$region_checkbox)
  })
  
  output$filtered_table <- renderTable({
    filtered_ed_df()
  })
}

shinyApp(ui = ui, server = server)