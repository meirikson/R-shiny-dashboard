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

education_df <- read_csv("processed_global_education.csv") |>
  mutate(
    Country = `Countries and areas`
  ) |>
  select(
    Region, 
    Country, 
    iso3, 
    Completion_Rate_Primary_Male, 
    Completion_Rate_Primary_Female, 
    Completion_Rate_Lower_Secondary_Male,
    Completion_Rate_Lower_Secondary_Female,
    Completion_Rate_Upper_Secondary_Male,
    Completion_Rate_Upper_Secondary_Female,
    Youth_15_24_Literacy_Rate_Male,
    Youth_15_24_Literacy_Rate_Female
  )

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
  # Output: plots and data frame
  page_fillable(
    layout_columns(
      plotOutput(outputId = "education_level_plot"),
      plotOutput(outputId = "literacy_rate_plot"),
      height = 200
    ),
    card(
      tableOutput(outputId = "filtered_table"), height = 100
    )
  )
)

# Define server logic required to draw a histogram ----
server <- function(input, output, session) {
  
  filtered_ed_df <- reactive({
    education_df |>
      filter(Region %in% input$region_checkbox)
  })
  
  grouped_ed_level_df <- reactive({
    filtered_ed_df() |>
      select(
        Region,
        Completion_Rate_Primary_Male, 
        Completion_Rate_Primary_Female, 
        Completion_Rate_Lower_Secondary_Male,
        Completion_Rate_Lower_Secondary_Female,
        Completion_Rate_Upper_Secondary_Male,
        Completion_Rate_Upper_Secondary_Female
      ) |>
      group_by(Region) |> 
      summarise(across(where(is.numeric), ~ mean(.x, na.rm = TRUE))) |>
      pivot_longer(
        cols = c(
          Completion_Rate_Primary_Male, 
          Completion_Rate_Primary_Female, 
          Completion_Rate_Lower_Secondary_Male,
          Completion_Rate_Lower_Secondary_Female,
          Completion_Rate_Upper_Secondary_Male,
          Completion_Rate_Upper_Secondary_Female
        ),
        names_to = "level", 
        values_to = "completion_rate"
      ) |>
      mutate(level = str_remove(level, "^Completion_Rate_")) |>
      mutate(
        sex = str_extract(level, "(Male|Female)$"),
        level = str_remove(level, "_(Male|Female)$")
      ) |>
    mutate(
      level = factor(level, levels = c("Primary", "Lower_Secondary", "Upper_Secondary"))
    )

  })
  
  output$filtered_table <- renderTable({
    filtered_ed_df()
  })
  
  output$education_level_plot <- renderPlot({
    grouped_ed_level_df() |>
    ggplot(aes(x = level, y = completion_rate, fill = sex)) +
      geom_bar(stat = "summary", fun = "mean", position = "dodge", color = "black") +
      scale_y_continuous(limits = c(0, 100), expand = c(0, 0)) +
      labs(
        title = "Average Completion Rate by Education Level and Sex",
        x = "Education Level",
        y = "Completion Rate (%)",
      ) +
      theme(
        plot.title = element_text(size = 18, face = "bold"),
        axis.text = element_text(size = 14),
        axis.title = element_text(size = 18)
      )
  })
  
  output$literacy_rate_plot <- renderPlot({
    filtered_ed_df() |> 
      select(
        Region,
        Country,
        Youth_15_24_Literacy_Rate_Male,
        Youth_15_24_Literacy_Rate_Female,
      ) |>
      ggplot(aes(x = Youth_15_24_Literacy_Rate_Female, y = Youth_15_24_Literacy_Rate_Male, color = Region)) +
      geom_point(size = 4) +
      geom_abline(slope = 1, intercept = 0, color = "black", linetype = "dotted") +
      labs(
        title = "Male vs Female Youth Literacy Rate",
        x = "Male Literacy Rate (%)",
        y = "Female Literacy Rate (%)",
      ) +
      theme(
        plot.title = element_text(size = 18, face = "bold"),
        axis.text = element_text(size = 14),
        axis.title = element_text(size = 18)
      ) +
      scale_x_continuous(limits = c(0, 100), expand = c(0, 0)) +
      scale_y_continuous(limits = c(0, 100), expand = c(0, 0))
      
  })
  
}

shinyApp(ui = ui, server = server)