
# Education Dashboard

## About the Project

This is a simple dashboard to get a quick overview of the differences in education from different regions around the world. The two features examined in this dashboard are: education level achieved for males vs females, and literacy rate for males vs females.

The dataset is sourced from [Kaggle - World Educational Data](https://www.kaggle.com/datasets/nelgiriyewithana/world-educational-data/data), compiled from UNESCO Institute for Statistics, UNICEF, and UN Statistics Division in 2021.

### Live Dashboard

[Dashboard here!](https://connect.posit.cloud/meirikson/content/019ce8d9-ca09-9e98-8da3-ced5042358d5)

## Getting Started

Download the repository from <https://github.com/meirikson/R-shiny-dashboard>:

```{bash}
git clone git@github.com:meirikson/R-shiny-dashboard.git
```

Make sure you have the needed libraries installed. In the R consol run:

```{R}
install.packages("shiny")
install.packages("bslib")
install.packages("tidyverse")
```

Load shiny library:

```{R}
library(shiny)
```

To run the dashboard locally, navigate to the project root direction and enter this command in the R consol:

```{R}
shiny::runApp("shinyapp")
```

## License

Distributed under the MIT license see `LICENSE.md` for more information.
