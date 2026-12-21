######################################

# Exploration: taxonomic resolution

######################################

load(here("data","processed","Replicate_Abun_Final_occurrence_df_v2.rda"))

## Choosing phylum ----

# How many species?
taxa_summary_df_1 <- Replicate_Abun_Final_occurrence_df_v2 %>%
  dplyr::filter(rank == "SPECIES") %>%
  dplyr::group_by(phylum,order) %>%
  dplyr::summarise(n_species = length(unique(scientificName)),
                   n_ind = sum(individualCount)) %>%
  dplyr::arrange(desc(n_species))

head(taxa_summary_df_1)

# Plot abundance
ggplot(taxa_summary_df_1,aes(x = phylum, y = n_ind)) +
  geom_bar(position = "stack", stat = "identity") +
  scale_x_discrete(guide = guide_axis(n.dodge = 3)) +
  ggtitle("Phyla") +
  theme_classic()
# Arthropoda is by far the most abundant phylum when we look at species-level data

# Plot species richness
ggplot(taxa_summary_df_1,aes(x = phylum, y = n_species)) +
  geom_bar(position = "stack", stat = "identity") +
  scale_x_discrete(guide = guide_axis(n.dodge = 3)) +
  ggtitle("Phyla") +
  theme_classic()
# Arthropoda is also by far the most species rich phylum

# Just to check, how many percent of individuals within Annelida and Mollusca are 
# identified to species level?
taxa_summary_df_2 <- Replicate_Abun_Final_occurrence_df_v2 %>%
  dplyr::group_by(phylum,rank) %>%
  dplyr::summarise(n_ind = sum(individualCount)) 


taxa_summary_df_2_1 <- taxa_summary_df_2 %>%
  dplyr::group_by(phylum) %>%
  dplyr::mutate(n_ind_tot = sum(n_ind)) %>%
  dplyr::ungroup()

taxa_summary_df_2_1 <- taxa_summary_df_2_1 %>%
  dplyr::mutate(n_ind_perc = round((n_ind/n_ind_tot)*100,digits = 2))
# Overall, 54 % of all individuals of the phylum Arthropoda are identified to species level
# Only 33% for Mollusca, 10% for Platyhelminthes, and 2 % for Annelida.
# Therefore, we choose to only include data from Arthropoda

## How many of the datapoints belong to arthropoda? ----

# Summarise number of individuals identified to species level, per phylum
# and how many percent that makes of of the total
taxa_summary_counts <- Replicate_Abun_Final_occurrence_df_v2 %>%
  dplyr::filter(rank == "SPECIES") %>%
  dplyr::group_by(phylum) %>%
  dplyr::summarise(n_ind_phylum = sum(individualCount))

taxa_summary_counts <- taxa_summary_counts %>%
  dplyr::mutate(percent_ind = n_ind_phylum/sum(n_ind_phylum))

sum(taxa_summary_counts$n_ind_phylum)

# How about the observations, and not the counts?
# Summarise the number of rows, each one represents an observation.
# We have no zero-counts in the dataset.
taxa_summary_obs <- Replicate_Abun_Final_occurrence_df_v2 %>%
  dplyr::filter(rank == "SPECIES") %>%
  dplyr::group_by(phylum) %>%
  dplyr::summarise(n_obs = n())

taxa_summary_obs <- taxa_summary_obs %>%
  dplyr::mutate(percent_obs = n_obs/sum(n_obs))

  
## Choosing orders within Arthropoda ----

# Phylum arthropoda df 
arthropoda_summary_df <- Replicate_Abun_Final_occurrence_df_v2 %>%
  filter(phylum == "Arthropoda") %>%
  group_by(order,rank) %>%
  summarize(nr_individuals = sum(individualCount),
            nr_obs = n(),
            taxon_list = paste0(unique(scientificName), collapse = ", "))

# For each order, how many percent of the total number of individual are identified to species level?
arthropoda_summary_df <- arthropoda_summary_df %>%
  dplyr::group_by(order) %>%
  dplyr::mutate(nr_individuals_order = sum(nr_individuals))

# Change to numeric
arthropoda_summary_df$nr_individuals <- as.numeric(arthropoda_summary_df$nr_individuals)
# Set the order of rank levels
arthropoda_summary_df$rank <- factor(arthropoda_summary_df$rank, 
                                     levels = c("ORDER","FAMILY",
                                                "GENUS","SPECIES"))

# Phylum plot
ggplot(arthropoda_summary_df,aes(x = reorder(order,-nr_individuals_order), y = nr_individuals, fill = rank)) +
  geom_bar(position = "stack", stat = "identity") +
  scale_x_discrete(guide = guide_axis(n.dodge = 3)) +
  xlab("Order") +
  ggtitle("Arthropoda") +
  theme_classic()

# Species level table  
arthropoda_species_summary_df <- arthropoda_summary_df %>%  
  filter(rank == "SPECIES") %>%
  mutate(species_ratio = nr_individuals/nr_individuals_order,
         species_percent = (nr_individuals/nr_individuals_order)*100)

# Investigate most relevant columns
arthropoda_species_summary_df %>% select(order,species_percent,nr_individuals_order) %>% arrange(desc(species_percent))

## Investigate time-aspect ----

# Were certain orders only identified to species level in recent years, for instance?

df_time_1 <- Replicate_Abun_Final_occurrence_df_v2 %>%
  dplyr::filter(phylum == "Arthropoda" & rank == "SPECIES") %>%
  dplyr::group_by(order,Year) %>%
  dplyr::summarise(n_ind = sum(individualCount))

df_time_1$Year <- as.numeric(df_time_1$Year)

# Plot
ggplot(df_time_1, aes(x = Year, y = n_ind)) +
  geom_point() +
  facet_grid(. ~ order)
# We see that for Diptera, there is a clear increase in number of species identified over time,
# which is in line with our expectations for this "dark taxa" group.
# Further support for removing Diptera. It is not well enough described taxonomically, meaning 
# that the resulting richness in our analyses can be affected by which years are sampled.
# If some lakes are sampled a long time ago, while others are sampled more recent, then the 
# more recent may seem more species rich due to the uneven taxonomic resolution.


# Original orders of interest, all still relevant
#orders <- c("Araneae","Isopoda","Ephemeroptera", 
#            "Amphipoda","Megaloptera","Coleoptera", 
#            "Trichoptera","Odonata","Hemiptera","Plecoptera")

# Based on the numbers, I would have selected the same orders, maybe with the exception of Hemiptera.
# Only 1-2% of these individuals are taken to species level.
