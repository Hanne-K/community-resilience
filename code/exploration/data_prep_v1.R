###########################################

# Earlier data version (v1), kept for provenance of data.rda

###########################################

# Earlier data version; produces data/raw/data.rda (used for lake IDs in 1_1)
load(here("data","raw","Replicate_Abun_Final_occurrence_df.rda"))

# orders of interest
orders <- c("Araneae","Isopoda","Ephemeroptera", 
            "Amphipoda","Megaloptera","Coleoptera", 
            "Trichoptera","Odonata","Hemiptera","Plecoptera")

# Filter to get data on species level & orders of interest
data <- Replicate_Abun_Final_occurrence_df %>%
  filter(order %in% orders,
         rank == "SPECIES") 

length(unique(data$Lake))
length(unique(data$LakeID))
# There are some lakenames that were misspelled in the invertebrate data, and some that have missing area.
# Clean manually
# Östra Helgtjärn should be Östra Helgtjärnen
data$Lake[data$Lake == "Östra Helgtjärn"] <- "Östra Helgtjärnen"
# St. Lummersjön should be "Stora Lummersjön"
data$Lake[data$Lake == "St. Lummersjön"] <- "Stora Lummersjön"
data$LakeID[data$Lake == "Stora Lummersjön"] <- 67
# St Skärsjön should be Stora Skärsjön
data$Lake[data$Lake == "St Skärsjön"] <- "Stora Skärsjön"
data$LakeID[data$Lake == "Stora Skärsjön"] <- 66
# Fjätsjon Övre should be Övre Fjätsjön
data$Lake[data$Lake == "Fjätsjön Övre"] <- "Övre Fjätsjön"
data$LakeID[data$Lake == "Övre Fjätsjön"] <- 22

# check
length(unique(data$Lake))
length(unique(data$LakeID))

# Now, fix the LakeID numbers
data <- data %>%
  mutate(LakeID = as.integer(factor(Lake, levels = unique(Lake))))

#save(data, 
#     file = here("data","raw","data.rda"))