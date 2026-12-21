###############################################

# 1_4 Remove outliers

###############################################

# Load the dataset
load(here("data","processed","data_v2.rda"))

# Remove four outlier counts ---------------------------------------------------

# Remove four outlier observations, where the individualCount seems to be erraneously high.
# See "exploration/data_exploration.R" for the full investigation.

counts_to_remove <- c("4848","3121","2135","1900")

data_v2_outliers_removed <- data_v2 %>%
  dplyr::filter(!individualCount %in% counts_to_remove)
# Now 83085 obs, so the correct number of obs removed (83089-83085 = 4)

# Remove lakes with insufficient data --------------------------------------------

# Three lakes , numbers 44, 81 and 10, have less than 200 individuals registered
# in total, and very few samples/years. We consider the data for these lakes
# insufficient for running SAD models and calculating reliable sensitivity and 
# resistance. Preliminary tests also showed issues with the model convergence for
# number 44, and issues with estimating variance and other parameters for model 
# 10.

# The individualcount averaged per event for these lakes is 6.5, 7, and 10.6.
# The lowest avg count after these three is 40 ind/sample.

lakes <- data_v2 %>%
  dplyr::select(Lake,LakeID) %>%
  dplyr::distinct()
# 10 Båtkåjaure
# 44 Latnjajaure
# 81 Tronntjärnarna

# Remove lakes
lakes_to_remove <- c("10","44","81")

data_v2_outliers_removed <- data_v2_outliers_removed %>%
  dplyr::filter(!LakeID %in% lakes_to_remove)
# Reduced to 82986 observations
# Lost 99 observations (83085-82986)

# Save
save(data_v2_outliers_removed, 
     file = here("data","processed","data_v2_outliers_removed.rda"))

