# 00_setup

# Install packages function
install.load.package <- function(x) {
  if (!require(x, character.only = TRUE)) {
    install.packages(x, repos = "http://cran.us.r-project.org")
  }
  require(x, character.only = TRUE)
}

# Vector specifying which packages to download/load
package_vec <- c("here", # general
                 "tidyverse",
                 "glmmTMB",
                 "dplyr",
                 "data.table", # for setnames
                 "readr",
                 "readxl",
                 "writexl",
                 "rgbif", # GBIF taxonomic backbone
                 "vegan", # species accumulation curves
                 "lme4",
                 "lmerTest",
                 "ggplot2", # for figures/visuals
                 "ggpubr",
                 "sf",
                 "rnaturalearth",
                 "rnaturalearthdata",
                 "ggspatial"
)

## Executing install & load for each package
sapply(package_vec, install.load.package)

# Needed by rnaturalearth::ne_countries(scale = "large"); not on CRAN
if (!requireNamespace("rnaturalearthhires", quietly = TRUE)) {
  install.packages("rnaturalearthhires",
                   repos = "https://ropensci.r-universe.dev", type = "source")
}

# Shared functions used by the pipeline scripts
source(here::here("code", "functions.R"))
