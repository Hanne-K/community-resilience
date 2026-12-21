###############################################

# Figure 3 Ecological parameters

###############################################

# Load mapdata
load(file = here::here("data","processed","mapdata_v2.rda"))


# Check appropriate distribution -----------------------------------------------

# Histogram
hist(mapdata$n_ind_avg, xlab = "Values")
plot(density(mapdata$n_ind_avg), main = "Density plot")

# QQ plot
qqnorm(log(mapdata$n_ind_avg))
qqline(log(mapdata$n_ind_avg))

# QQ plot
qqnorm(mapdata$n_ind_avg)
qqline(mapdata$n_ind_avg)


## Figure 2 ----

# Combined figure
jpeg(here::here("results","figures","fig_3_ecol_param.jpg"),
     width = 170, height = 120, units="mm", res=600)

par(mfrow = c(2, 3), mgp = c(2, 0.5, 0), tck = -0.015, oma = c(1, 1, 1, 0.1), mar = c(3, 3, 1.5, 1))

# Correlations among the ecological parameters
scatter_panel(mapdata$n_sp, mapdata$n_ind_avg, "Species richness", "Total abundance",
              panel_label = "a", stats = add_correlation)
scatter_panel(mapdata$n_ind_avg, mapdata$mean_abundance_sp, "Total abundance", "Mean abundance per species",
              panel_label = "b", stats = add_correlation)
scatter_panel(mapdata$mean_abundance_sp, mapdata$n_sp, "Mean abundance per species", "Species richness",
              panel_label = "c", stats = add_correlation)

# Total variance against the ecological parameters
scatter_panel(mapdata$n_sp, mapdata$sigma_2, "Species richness", "Total variance",
              panel_label = "d", stats = add_regression_bottom)
scatter_panel(mapdata$n_ind_avg, mapdata$sigma_2, "Total abundance", "Total variance",
              panel_label = "e", stats = add_regression_bottom)
scatter_panel(mapdata$mean_abundance_sp, mapdata$sigma_2, "Mean abundance per species", "Total variance",
              panel_label = "f", stats = add_regression_bottom)

dev.off()
