#######################################################

# Table S1.1 Lake level information

#######################################################

# Load mapdata
load(file = here::here("data","processed","mapdata_v2.rda"))

# Table S1.1
table_S1_1 <- mapdata %>%
  dplyr::select(Lake,LakeID,Latitude,Longitude,Area,mean_totP,n_sp,n_year,n_ind_avg,z,I,sigma_2,sigma_h2,sigma_c2,sigma_s2) %>%
  dplyr::arrange(LakeID)

# Round
table_S1_1 <- table_S1_1 %>% 
  dplyr::mutate(across(c(n_ind_avg), round, 0)) %>%
  dplyr::mutate(across(c(Area,mean_totP,z,I,sigma_2,sigma_h2,sigma_s2,sigma_c2), round, 2)) 

# Save as df
writexl::write_xlsx(table_S1_1, path = here::here("results","tables","table_S1_1.xlsx"))
