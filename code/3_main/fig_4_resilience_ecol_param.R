#######################################################

# Figure 4 Resilience and ecological parameters

#######################################################

# Load mapdata
load(file = here::here("data","processed","mapdata_v2.rda"))

# Figure 4 ---------------------------------------------------------------------

ylab_z <- expression(Community~sensitivity~(italic(z)))
ylab_I <- expression(Community~resistance~(italic(I)))

# Combined figure
jpeg(here::here("results","figures","fig_4_resilience_ecol_param.jpg"),
     width = 170, height = 110, units="mm", res=600)

par(mfrow = c(2, 3), mgp = c(2, 0.5, 0), tck = -0.015, oma = c(1, 1, 1, 0.1), mar = c(3, 3, 1.5, 1))

# SENSITIVITY
scatter_panel(mapdata$n_sp, mapdata$z, "Species richness", ylab_z, panel_label = "a")
scatter_panel(mapdata$n_ind_avg, mapdata$z, "Total abundance", ylab_z)
scatter_panel(mapdata$mean_abundance_sp, mapdata$z, "Mean abundance per species", ylab_z)

# RESISTANCE
scatter_panel(mapdata$n_sp, mapdata$I, "Species richness", ylab_I, panel_label = "b")
scatter_panel(mapdata$n_ind_avg, mapdata$I, "Total abundance", ylab_I)
scatter_panel(mapdata$mean_abundance_sp, mapdata$I, "Mean abundance per species", ylab_I)

dev.off()
