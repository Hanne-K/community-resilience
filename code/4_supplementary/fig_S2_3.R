######################################

# Supplementary figure S2.3

######################################

# Sensitivity and resistance versus variance components

# Load  suppl_table
load(file = here::here("results","models","suppl_table.rda"))

# Figure S2.3 ------------------------------------------------------------------

# z and I vs variance & variance components

ylab_z <- expression(Community~sensitivity~(italic(z)))
ylab_I <- expression(Community~resistance~(italic(I)))

# Combined figure
jpeg(here::here("results","figures","fig_S2_3.jpg"), 
     width = 110, height = 170, units="mm", res=600)

par(mfrow = c(4, 2), mgp = c(2, 0.5, 0), tck = -0.015, oma = c(1, 1, 1, 0.1), mar = c(3, 3, 1.5, 1))

scatter_panel_10_20(suppl_table$sigma_2, suppl_table$z, suppl_table$n_year,
                    "Total variance", ylab_z, panel_label = "a")
scatter_panel_10_20(suppl_table$sigma_2, suppl_table$I, suppl_table$n_year,
                    "Total variance", ylab_I, panel_label = "b")
scatter_panel_10_20(suppl_table$rel_h2*100, suppl_table$z, suppl_table$n_year,
                    "% Species heterogeneity", ylab_z, panel_label = "c")
scatter_panel_10_20(suppl_table$rel_h2*100, suppl_table$I, suppl_table$n_year,
                    "% Species heterogeneity", ylab_I, panel_label = "d")
scatter_panel_10_20(suppl_table$rel_s2*100, suppl_table$z, suppl_table$n_year,
                    "% Species-specific env. effects", ylab_z, panel_label = "e")
scatter_panel_10_20(suppl_table$rel_s2*100, suppl_table$I, suppl_table$n_year,
                    "% Species-specific env. effects", ylab_I, panel_label = "f")
scatter_panel_10_20(suppl_table$rel_c2*100, suppl_table$z, suppl_table$n_year,
                    "% Common env. effects", ylab_z, panel_label = "g")
scatter_panel_10_20(suppl_table$rel_c2*100, suppl_table$I, suppl_table$n_year,
                    "% Common env. effects", ylab_I, panel_label = "h")

dev.off()

# Statistical tests of differences ---------------------------------------------

# Does the slope differ?
# The 29 lakes are paired, i.e., we need to account for paired observations

suppl_table$LakeID <- as.factor(suppl_table$LakeID)
suppl_table$n_year <- as.factor(suppl_table$n_year)

# Total variance
## sensitivity
model_var_z <- lmerTest::lmer(z ~ sigma_2 * n_year + (1|LakeID), data = suppl_table)
summary(model_var_z) 
  # sign. differences in slope between 10 and 20 years

## resistance
model_var_I <- lmerTest::lmer(I ~ sigma_2 * n_year + (1|LakeID), data = suppl_table)
summary(model_var_I) 
  # not sign. differences in slope between 10 and 20 years

# Total variance against year
model_var <- lmerTest::lmer(sigma_2 ~ n_year + (1|LakeID), data = suppl_table)
summary(model_var) 
  # n_year20    -0.08438    0.12544 28.00000  -0.673    0.507 

# Plot it
ggplot(suppl_table, aes(x = n_year, y = sigma_2)) +
  geom_boxplot()

# species heterogeneity
model_h2_z <- lmerTest::lmer(z ~ rel_h2 * n_year + (1|LakeID), data = suppl_table)
summary(model_h2_z) # no sign. differences in slope between 10 and 20 years

model_h2_I <- lmerTest::lmer(I ~ rel_h2 * n_year + (1|LakeID), data = suppl_table)
summary(model_h2_I) # no sign. differences in slope between 10 and 20 years

# species-specific env. effects
model_s2_z <- lmerTest::lmer(z ~ rel_s2 * n_year + (1|LakeID), data = suppl_table)
summary(model_s2_z) # no sign. differences in slope between 10 and 20 years

model_s2_I <- lmerTest::lmer(I ~ rel_s2 * n_year + (1|LakeID), data = suppl_table)
summary(model_s2_I) # no sign. differences in slope between 10 and 20 years

# common env. effects
model_c2_z <- lmerTest::lmer(z ~ rel_c2 * n_year + (1|LakeID), data = suppl_table)
summary(model_c2_z) # no sign. differences in slope between 10 and 20 years

model_c2_I <- lmerTest::lmer(I ~ rel_c2 * n_year + (1|LakeID), data = suppl_table)
summary(model_c2_I) # no sign. differences in slope between 10 and 20 years
