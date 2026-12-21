######################################

# Supplementary figure S2.2

######################################

# Figure showing sensitivity and resistance against ecological parameters
# for 10 and 20 year data subset

# Load  suppl_table
load(file = here::here("results","models","suppl_table.rda"))

# Figure -----------------------------------------------------------------------

ylab_z <- expression(Community~sensitivity~(italic(z)))
ylab_I <- expression(Community~resistance~(italic(I)))

# Combined figure
jpeg(here::here("results","figures","fig_S2_2.jpg"), 
     width = 170, height = 110, units="mm", res=600)

par(mfrow = c(2, 3), mgp = c(2, 0.5, 0), tck = -0.015, oma = c(1, 1, 1, 0.1), mar = c(3, 3, 1.5, 1))

# SENSITIVITY
scatter_panel_10_20(suppl_table$n_sp, suppl_table$z, suppl_table$n_year,
                    "Species richness", ylab_z, panel_label = "a")
scatter_panel_10_20(suppl_table$n_ind_avg, suppl_table$z, suppl_table$n_year,
                    "Total abundance", ylab_z)
scatter_panel_10_20(suppl_table$mean_abundance_sp, suppl_table$z, suppl_table$n_year,
                    "Mean abundance per species", ylab_z)

# RESISTANCE
scatter_panel_10_20(suppl_table$n_sp, suppl_table$I, suppl_table$n_year,
                    "Species richness", ylab_I, panel_label = "b")
scatter_panel_10_20(suppl_table$n_ind_avg, suppl_table$I, suppl_table$n_year,
                    "Total abundance", ylab_I)
scatter_panel_10_20(suppl_table$mean_abundance_sp, suppl_table$I, suppl_table$n_year,
                    "Mean abundance per species", ylab_I)

dev.off()

# Statistical tests of differences ---------------------------------------------

# Does the slope differ?
# The 29 lakes are paired, i.e., we need to account for paired observations

suppl_table$LakeID <- as.factor(suppl_table$LakeID)
suppl_table$n_year <- as.factor(suppl_table$n_year)

# SENSITIVITY
#model_sp_z <- lme4::lmer(z ~ n_sp * n_year + (1|LakeID), data = suppl_table)
#summary(model_sp_z) 

model_sp_z <- lmerTest::lmer(z ~ n_sp * n_year + (1|LakeID), data = suppl_table)
summary(model_sp_z) # no sign. differences in slope between 10 and 20 years

model_ab_sample_z <- lmerTest::lmer(z ~ n_ind_avg * n_year + (1|LakeID), data = suppl_table)
summary(model_ab_sample_z) # no sign. differences in slope between 10 and 20 years

model_ab_sp_z <- lmerTest::lmer(z ~ mean_abundance_sp * n_year + (1|LakeID), data = suppl_table)
summary(model_ab_sp_z) # no sign. differences in slope between 10 and 20 years

# RESISTANCE
model_sp_I <- lmerTest::lmer(I ~ n_sp * n_year + (1|LakeID), data = suppl_table) 
summary(model_sp_I) # differences in slope between 10 and 20 years

model_ab_sample_I <- lmerTest::lmer(I ~ n_ind_avg * n_year + (1|LakeID), data = suppl_table) 
summary(model_ab_sample_I) # differences in slope between 10 and 20 years

model_ab_sp_I <- lmerTest::lmer(I ~ mean_abundance_sp * n_year + (1|LakeID), data = suppl_table) 
summary(model_ab_sp_I) # differences in slope between 10 and 20 years

