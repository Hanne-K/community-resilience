#######################################################

# Table S1.2 Species level information

#######################################################

## Load correct file
load(file = here::here("data","processed","data_countSum.rda"))
# 29838 observations

# Species list
table_S1_2 <- data_countSum %>%
  dplyr::group_by(scientificName,order) %>%
  dplyr::summarize(
            mean_ind_sample = round(mean(individualCount_tot), digits = 0),
            max_ind_sample = max(individualCount_tot),
            nr_lakes = length(unique(LakeID))
            ) %>%
  dplyr::arrange(-desc(order),-desc(scientificName))

# Save as excel
writexl::write_xlsx(table_S1_2, path = here::here("results","tables","table_S1_2.xlsx"))

