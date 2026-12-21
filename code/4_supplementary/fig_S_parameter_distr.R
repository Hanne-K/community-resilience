#######################################################

# Supplementary figures on parameter distributions

#######################################################

# Histograms -------------------------------------------------------------------
# Histogram of sensitivity and resistance
# Total variance, species heterogeneity

# Load mapdata
load(file = here::here("data","processed","mapdata_v2.rda"))

hist_panel <- function(var, xlab) {
  ggplot(mapdata, aes(x = .data[[var]])) +
    geom_histogram( color="black", alpha=0.4, position = 'identity') +
    theme_classic()+
    labs(x = xlab, y = "Frequency")
}

hist_vars <- c(z        = "Sensitivity (z)",
               I        = "Resistance (I)",
               sigma_2  = "Total variance",
               sigma_h2 = "Species heterogeneity",
               sigma_s2 = "Species-specific\nenv. effects",
               sigma_c2 = "Common env. effects")

fig_hists <- unname(Map(hist_panel, names(hist_vars), hist_vars))

# PLot all together

jpeg(here::here("results","figures","fig_hist_z_I_variance.jpg"),
     width = 170, height = 140, units="mm", res=600)

fig_hist_z_I <- ggpubr::ggarrange(plotlist = fig_hists, ncol = 3, nrow = 2)
fig_hist_z_I

dev.off()

# Figure for sensitivity and resistance ----------------------------------------

jpeg(here::here("results","figures","fig_correlation_z_I.jpg"),
     width = 110, height = 110, units="mm", res=600)

par(mfrow = c(1, 1), mgp = c(2, 0.5, 0), tck = -0.015, oma = c(1, 1, 1, 0.1), mar = c(3, 3, 1.5, 1))

scatter_panel(mapdata$z, mapdata$I, "Sensitivity (z)", "Resistance (I)",
              stats = add_correlation)

dev.off()
