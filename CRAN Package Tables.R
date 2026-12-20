# Get table about the latest CRAN Packages
rm(list = ls())
options(timeout = 300)
print(getwd())

# Las dependencias se instalan en el workflow (automaticrun.yml), no aqui.
# library() falla de inmediato y con un error claro si algo no cargo,
# a diferencia de pacman::p_load(), que solo avisa y deja seguir el script
# hasta que truena mas adelante con un error confuso.
library(readr)
library(rvest)
library(janitor)
library(dplyr)

day <- Sys.Date()
dir <- ("data/")

# Check if directory exists, if not create it
if (!dir.exists(dir)) {
  dir.create(dir, recursive = TRUE)
}

content <- read_html(
  "https://cran.r-project.org/web/packages/available_packages_by_date.html"
)

table <- content %>% html_table(fill = TRUE)

table <- table[[1]] %>%
  clean_names()

table <-
  table %>%
  mutate(
    link = paste0(
      "https://cran.r-project.org/web/packages/", table$package, "/index.html"
    ),
    "package manual" = paste0(
      "https://cran.r-project.org/web/packages/", table$package, "/",
      table$package, ".pdf"
    )
  )

write_csv(
  table, file = paste0(dir, day, " weekly cran package table.csv")
)
