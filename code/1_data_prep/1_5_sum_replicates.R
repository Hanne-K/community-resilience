###############################################

# 1_5 Sum replicates

###############################################

# Then, we create a df with the total sum of ind. per species and parent event.
# The sampling effort is now the same across all parent events (5 replicates)

load(file = here("data","processed","data_v2_outliers_removed.rda"))

# Create averaged 
data_countSum <- data_v2_outliers_removed %>%
  dplyr::group_by(Lake,LakeID,Year,Month,Day,original_sample,scientificName,order,family,genus,species) %>%
  dplyr::summarise(individualCount_tot = sum(individualCount)) %>%
  dplyr::ungroup()

# Prep column
data_countSum$Year <- as.numeric(data_countSum$Year)

# Save
save(data_countSum, file = here::here("data","processed","data_countSum.rda"))

# Inspect values
ggplot(data = data_countSum, aes(x = individualCount_tot)) +
  geom_histogram( color="black", alpha=0.6, position = 'identity', bins = 100) +
  theme_classic()+
  labs(x = "Abundance", y = "Frequency")