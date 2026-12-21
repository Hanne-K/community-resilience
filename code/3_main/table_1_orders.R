#######################################################

# Table 1 order level summary stats

#######################################################

## Load correct file
load(file = here::here("data","processed","data_countSum.rda"))
# 29838 observations

# Species count and lake presence
taxa_summary_df_1 <- data_countSum %>%
  dplyr::group_by(order) %>%
  dplyr::summarise(n_species = length(unique(scientificName)),
                   n_lakes = length(unique(LakeID))) %>%
  dplyr::arrange(order)
                   
# Mean and max ind per sample
# Summary df, taking the sum of ind per order per sample
taxa_summary_df_2 <- data_countSum %>%
  dplyr::group_by(original_sample,order) %>%
  dplyr::summarise(n_ind = sum(individualCount_tot))

taxa_summary_df_3 <- taxa_summary_df_2 %>%
  dplyr::group_by(order) %>%
  dplyr::summarise(max_ind = max(n_ind),
                   mean_ind = round(mean(n_ind), digits = 0))

# Table 1
table_1 <- left_join(taxa_summary_df_1,taxa_summary_df_3,
                     by = "order")

# How many unique species?
sum(table_1$n_species) # 219

# Save Table 1 as excel
writexl::write_xlsx(table_1, 
                    path = here::here("results","tables","table_1.xlsx"))

            