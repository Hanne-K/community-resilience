######################################

# 1_3 Taxa selection

######################################

# Taxa check in "1_2_taxa_gbif.R" and "exploration/taxa_exploration.R"

load(here("data","processed","Replicate_Abun_Final_occurrence_df_v2.rda"))

# Keep only selected orders within Arthropoda ----
# orders of interest
orders <- c("Araneae","Isopoda","Ephemeroptera", 
            "Amphipoda","Megaloptera","Coleoptera", 
            "Trichoptera","Odonata","Hemiptera","Plecoptera")

# Keep only species level data ----

# Filter to get data on species level & orders of interest
data_v2 <- Replicate_Abun_Final_occurrence_df_v2 %>%
  filter(order %in% orders,
         rank == "SPECIES") # now 83089 observations

## Save data_v2 ----

save(data_v2, 
     file = here("data","processed","data_v2.rda"))