######################################

# 2_2 Lake covariates (area, total phosphorus)

######################################

# Add data on lake area and total phosphorous to each lake.

# Prep -------------------------------------------------------------------------

# Create list of lake names 
# Main data frame
load(file = here::here("data","processed","data_countSum.rda"))

# Unique lake names and IDs
lakes <- data_countSum %>%
  dplyr::select(Lake,LakeID) %>%
  dplyr::distinct()

# Df with list of lakes and data -----------------------------------------------

# Save a list of lakenames, years and number of years
lake_summary_SLU <- data_countSum %>%
  dplyr::group_by(Lake) %>%
  dplyr::summarize(n_years = length(unique(Year)),
                years = paste0(unique(Year), collapse = ", "),
                first_year = min(Year),
                last_year = max(Year))

# Save as excel
writexl::write_xlsx(lake_summary_SLU, path = here::here("results","tables","lake_summary_SLU.xlsx"))


# Lake area --------------------------------------------------------------------

# Lake coordinates and size (sourced from the VISS website)
lake_info <- read.csv(here("data","raw","LakeInfo.csv"))

lakes <- merge(lakes, lake_info, by = c("Lake"), all = TRUE)
lakes <- lakes %>%
  dplyr::select(Lake,LakeID,Lake.ID,Latitude,Longitude,Area) %>% 
  tidyr::drop_na(LakeID)
  # also added Lake.ID which is the official EU id

# Results data frame
#If needed, get "res_tbll" here
load(file = here::here("results","models","res_tbll_with_diagnostics_reduced_model.rda")) # res_tbll

## Save to mapdata ----

# Add area and coordinates to results df
mapdata <- merge(res_tbll, lakes, by = "LakeID")

# Add total phosphorous data ---------------------------------------------------

# List of lakes with ID info
lakes

## Import data from SLU ----

# The site had a limit on the amount of data that could be exported at once
# Selections: Sampling medium: lake, product: water chemistry, parameter: tot-P
# Download options: txt file, long format, standard units mg/L
# Our occurrence data is from 1995-2021

# Set column names
new_colnames <- c("Monitoring_station",
                  "National_monitoring_ID",
                  "MD-MVM_ID",
                  "EU_ID",
                  "Station_coord_N_X",
                  "Station_coord_E_Y",
                  "Sampling_locality",
                  "National_sampling_locality_ID",
                  "EU_ID_sampling_locality_level",
                  "Sampling_locality_coord_N_X",
                  "Sampling_locality_coord_E_Y",
                  "Coordinate_system",
                  "Sample_medium",
                  "Program",
                  "Sub_program",
                  "Project",
                  "County",
                  "Municipality",
                  "MS_CD_C2",
                  "MS_CD_C3",
                  "MS_CD_C4",
                  "sample_ID",
                  "sample_datum",
                  "sample_year",
                  "sample_month",
                  "sample_day",
                  "min_samplingdepth_m",
                  "max_samplingdepth_m",
                  "examination_type",
                  "sample_comment",
                  "tot_P_microgr_L"
)

# Read one export: remove column 32, set column names and keep records from
# the study lakes only
read_tot_P <- function(period) {
  d <- readr::read_delim(
    here::here("data","raw","tot_P",
               period,
               "slu_mvm_Matvarden_Vattenkemi_data.txt"),
    delim = "\t",
    locale = locale(encoding = "UTF-16"),
    show_col_types = FALSE
  )
  d <- d[,-32]
  colnames(d) <- new_colnames
  d %>% filter(EU_ID %in% lakes$Lake.ID)
}

### Merge ----

# Combine the three exports (1994-2004, 2004-2014, 2014-2022) to one file
data_tot_P_1994_2022 <- rbind(read_tot_P("slu_mvm_1994_2004"),
                              read_tot_P("slu_mvm_2004_2014"),
                              read_tot_P("slu_mvm_2014_2022"))

# Save
save(data_tot_P_1994_2022, file = here::here("data","processed","data_tot_P_1994_2022.rda"))

## Cleanup ----

# Keep only 1995-2021
# Remove faulty samples [1] etc, which the comment states were incorrectly processed
# Change <1 to 0
# Remove make empty rows "" into NA, then remove these rows
# Fix issue from Windows, with carriage return character "9\r"

# Ensure numeric
data_tot_P_1994_2022$sample_year <- as.numeric(data_tot_P_1994_2022$sample_year)

data_tot_P_clean <- data_tot_P_1994_2022 %>%
  dplyr::filter(sample_year > 1994 & sample_year < 2022) %>% # keep data from 1995-2021
  dplyr::filter(!str_detect(tot_P_microgr_L,"\\[")) %>% # remove all entries with brackets
  dplyr::mutate(tot_P_microgr_L = ifelse(str_detect(tot_P_microgr_L, "\\<"),"0",tot_P_microgr_L)) %>%
  dplyr::mutate(across(tot_P_microgr_L, ~ gsub("\r", "", .))) %>% # fix issue with carriage return character
  dplyr::mutate(tot_P_microgr_L = str_replace_all(tot_P_microgr_L, ",",".")) %>% # change comma
  dplyr::mutate(tot_P_microgr_L = as.numeric(tot_P_microgr_L))

# Save
save(data_tot_P_clean, file = here::here("data","processed","data_tot_P_clean.rda"))

## Check sampling across lakes ----

# Have all of our study lakes been sampled?
lakes_sampled_tot_P <- data_tot_P_clean %>%
  dplyr::group_by(Monitoring_station,EU_ID) %>%
  dplyr::summarise(n_samples = length(unique(sample_ID)),
                   n_years = length(unique(sample_year)),
                   years = paste0(unique(sample_year), collapse = ", "))
  # yes, all have been sampled repeatedly

## Aggregate tot-P measurements ----

# We have multiple measurements of total phosphorous from all lakes
# Average multiple depth measures from same date
data_tot_P_depth_collapsed <- data_tot_P_clean %>%
  dplyr::group_by(Monitoring_station,EU_ID,sample_datum) %>%
  dplyr::summarise(totP_event = mean(tot_P_microgr_L, na.rm = TRUE),
                   .groups = "drop")

# Get lake-level tot-P, a long-term average
lake_tot_P <- data_tot_P_depth_collapsed %>%
  dplyr::group_by(Monitoring_station,EU_ID) %>%
  dplyr::summarise(
    mean_totP = mean(totP_event, na.rm = TRUE),
    median_totP = median(totP_event, na.rm = TRUE),
    n_samples_totP = n(),
    .groups = "drop"
  )

# Rename the three stations that are spelled differently between our dfs
lake_tot_P <- lake_tot_P %>%
  dplyr::mutate(Monitoring_station = case_when(
    Monitoring_station == "Allgjutten" ~ "Allgjuttern",
    Monitoring_station == "Yngern" ~ "N. Yngern",
    Monitoring_station == "Väster-Rännöbodsjön" ~ "V. Rännöbodsjön",
    TRUE ~ Monitoring_station
  ))

# Save
save(lake_tot_P, file = here::here("data","processed","lake_tot_P.rda"))

## Save to mapdata ----

# Add total P to df
mapdata <- merge(mapdata,lake_tot_P, 
                          by.x = "Lake", 
                          by.y = "Monitoring_station",
                          all.x = TRUE)

# Calculate relative contribution of variance components -----------------------

# How important are the different variance components relatively?
mapdata$rel_h2 <- mapdata$sigma_h2/mapdata$sigma_2
mapdata$rel_s2 <- mapdata$sigma_s2/mapdata$sigma_2
mapdata$rel_c2 <- mapdata$sigma_c2/mapdata$sigma_2

# Calculate the derived ecological parameter -----------------------------------

mapdata <- mapdata %>%
  dplyr::mutate(mean_abundance_sp = mapdata$n_ind_avg/mapdata$n_sp)

# Save
save(mapdata, file = here::here("data","processed","mapdata_v2.rda"))

