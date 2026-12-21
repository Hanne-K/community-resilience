######################################

# Supplementary figure S2.1

######################################

# Load  suppl_table
load(file = here::here("results","models","suppl_table.rda"))

# Load the tables for 10 and 20 years separately
load(file = here("results","models","res_tbll_suppl10.rda"))
load(file = here("results","models","res_tbll_suppl20.rda"))


# Test whether timeseries length affects z and I -------------------------------

# Test for normal distribution
# Resistance
diff_I <- res_tbll10$I - res_tbll20$I
hist(diff_I,
     xlab = "Difference in resistance (10-year vs 20-year)",
     main = "")
qqnorm(diff_I)
qqline(diff_I)

# Sensitivity
diff_z <- res_tbll10$z - res_tbll20$z
hist(diff_z,
     xlab = "Difference in sensitivity (10-year vs 20-year)",
     main = "")
qqnorm(diff_z)
qqline(diff_z)

# Make sure the same lakes are compared
paired <- dplyr::inner_join(res_tbll10, res_tbll20, by = "LakeID", suffix = c("_10", "_20"))
diff_I <- paired$I_10 - paired$I_20

# Paired, t-test
t.test(paired$I_10, paired$I_20, paired = TRUE) # resistance
  # OLD RUN: # sign. differences, p = 1.627e-06, t = 6.0348, mean difference 0.04
  # NEW: sign. differences, p = 1.843e-07, t = 6.8658, mean difference 0.040
t.test(paired$z_10, paired$z_20, paired = TRUE) # sensitivity
  # not sign. differences. (z slightly larger for 10 than for 20 years)

# Wilcox test (NOT REPORTED)
wilcox.test(paired$z_10, paired$z_20, paired = TRUE)
# not sign.
wilcox.test(paired$I_10, paired$I_20, paired = TRUE)
# sign. differences

# Figure -----------------------------------------------------------------------

# Create histogram for sensitivity and resistance, for both 10 and 20 years

# Make n_year a factor
suppl_table$n_year <- as.factor(suppl_table$n_year)

fig_hist_z <- suppl_table %>%
  ggplot( aes(x=z, fill=n_year)) +
  geom_histogram( color="black", alpha=0.6, position = 'identity') +
  scale_fill_manual(values=c("#69b3a2", "#404080")) +
  theme_classic()+
  labs(fill = "Number of\n years",x = "Sensitivity (z)", y = "Frequency")

fig_hist_I <- suppl_table %>%
  ggplot( aes(x=I, fill=n_year)) +
  geom_histogram( color="black", alpha=0.6, position = 'identity') +
  scale_fill_manual(values=c("#69b3a2", "#404080")) +
  theme_classic()+
  labs(fill = "Number of\n years",x = "Resistance (I)", y = "Frequency")

# #e9ecef
# Combine figures
jpeg(here::here("results","figures","fig_S2_1_hist_10_20.jpg"), 
     width = 130, height = 120, units="mm", res=600)

fig_hist_z_I <- ggpubr::ggarrange(fig_hist_z,fig_hist_I,
                                  ncol = 1, nrow = 2, labels = c("a","b"))
fig_hist_z_I

dev.off()



