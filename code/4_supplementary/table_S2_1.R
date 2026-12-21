#######################################################

# Table S2.1 10 and 20 years results

#######################################################

# Full one
# Lake	Latitude	Longitude	Area	Tot. P	Sp.	Yr.	Ab.	z	I	??2	??h2	??c2	 ??s2

# This one
# Lake	No. Yrs.	No. Sp.	Tot. Ab.	z	I	??2	??h2	??s2	??c2	??o2

# Reorder:
# # Lake	No. Yrs.	No. Sp.	(Tot. Ab.)	z	I	??2	??h2	??s2	??c2
# Tot ab should be average abundance per sample

# Load  suppl_table
load(file = here::here("results","models","suppl_table.rda"))

# Structure summary df

table_S2_1 <- suppl_table %>%
  dplyr::select(Lake,n_year,n_sp,n_ind_avg,z,I,sigma_2,sigma_h2,sigma_s2,sigma_c2) %>%
  dplyr::arrange(-desc(Lake),-desc(n_year))

# Round
table_S2_1 <- table_S2_1 %>% 
  dplyr::mutate(across(c(n_ind_avg), round, 0)) %>%
  dplyr::mutate(across(c(z, I), round, 2)) %>%
  dplyr::mutate(across(c(sigma_2,sigma_h2,sigma_s2,sigma_c2), round, 2)) 

# Save as excel
writexl::write_xlsx(table_S2_1, path = here::here("results","tables","table_S2_1.xlsx"))
