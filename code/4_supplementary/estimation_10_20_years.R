######################################

# Supplementary estimation

######################################

# Load data 
load(here("data","processed","data_countSum.rda"))

data <- data_countSum

# Supplementary estimation -----------------------------------------------------

# Subset for 20 years
data_20 <- data %>%
  filter(Year > 2001)

sum_20 <- data_20 %>%
  group_by(LakeID) %>%
  summarise(n_year = n_distinct(Year), 
            .groups = "drop") 

table(sum_20$n_year)
data_20 <- merge(data_20, sum_20, by = "LakeID")
data_20 <- data_20 %>%
  filter(n_year == 20)
length(unique(data_20$LakeID))
# There are 29 lakes that were sampled every year in the 20-year period 
# from 2001 to 2021

# Subset for 10 years - random selection
select_random_timeseries <- function(df) {
  start_year <- sample(2002:2012, 1)  # Randomly select a start year between 2002 and 2012
  end_year <- start_year + 9          # Define the end year as 10 years after the start year
  df %>% filter(Year >= start_year & Year <= end_year)
}

# Set seed for reproducibility
set.seed(123)

data_10 <- data_20 %>%
  dplyr::group_by(LakeID) %>%
  nest() %>%
  dplyr::mutate(data = map(data, select_random_timeseries)) %>%
  unnest(data)

# Remove the n_year column from data_20
data_10 <- data_10 %>% dplyr::select(-n_year)

sum_10 <- data_10 %>%
  group_by(LakeID) %>%
  summarise(n_year = n_distinct(Year), 
            .groups = "drop") 

table(sum_10$n_year)
data_10 <- merge(data_10, sum_10, by = "LakeID")

data_10 <- data_10 %>%
  dplyr::filter(n_year == 10)
length(unique(data_10$LakeID))

# Models -----------------------------------------------------------------------
# Same SAD model as in 2_1_sad_models.R (see functions.R), without diagnostics

# With 20 years of data
res_tbll20 <- fit_sad_lakes(dataset = data_20, diagnostics = FALSE)$res_tbll

save(res_tbll20, file = here("results","models","res_tbll_suppl20.rda"))

# With 10 years of data
res_tbll10 <- fit_sad_lakes(dataset = data_10, diagnostics = FALSE)$res_tbll

save(res_tbll10, file = here("results","models","res_tbll_suppl10.rda"))


## Merge tables ----

# Create one shared table 
suppl_table <- bind_rows(res_tbll20, res_tbll10)

# add lake names
lakenames <- data %>%
  dplyr::select("Lake", "LakeID") %>%
  distinct()

suppl_table <- merge(suppl_table, lakenames, by = "LakeID")

## Add calculations ----

# Calculate relative contribution of variance components 

# How important are the different variance components relatively?
suppl_table$rel_h2 <- suppl_table$sigma_h2/suppl_table$sigma_2
suppl_table$rel_s2 <- suppl_table$sigma_s2/suppl_table$sigma_2
suppl_table$rel_c2 <- suppl_table$sigma_c2/suppl_table$sigma_2

# Calculate the derived ecological parameter ----

suppl_table <- suppl_table %>%
  dplyr::mutate(mean_abundance_sp = suppl_table$n_ind_avg/suppl_table$n_sp)

# Save ----

save(suppl_table, file = here::here("results","models","suppl_table.rda"))
