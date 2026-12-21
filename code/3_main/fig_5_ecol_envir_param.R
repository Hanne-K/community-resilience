#######################################################

# Figure 5 Ecological and environmental parameters

#######################################################

# Load mapdata
load(file = here::here("data","processed","mapdata_v2.rda"))

# Figure 3  ----

log_totP <- log(mapdata$mean_totP)
log_area <- log(mapdata$Area)
totP_ticks <- list(x_at = 1:4, x_labels = c("1","2","3","4"))
area_ticks <- list(x_at = -4:4, x_labels = c("-4","","-2","","0","","2","","4"))

jpeg(here::here("results","figures","fig_5_ecol_envir_param_long.jpg"),
     width = 170, height = 190, units="mm", res=600)

par(mfrow = c(4, 3), mgp = c(2, 0.5, 0), tck = -0.015, oma = c(1, 1, 1, 0.1), mar = c(3, 3, 1.5, 1))

# RICHNESS
scatter_panel(log_totP, mapdata$n_sp, "log(Total phosphorus)", "Species richness",
              panel_label = "a", x_at = totP_ticks$x_at, x_labels = totP_ticks$x_labels)
scatter_panel(log_area, mapdata$n_sp, "log(Lake area)", "Species richness",
              x_at = area_ticks$x_at, x_labels = area_ticks$x_labels, xlim = c(-4,4))
scatter_panel(mapdata$Latitude, mapdata$n_sp, "Latitude", "Species richness")

# MEAN ABUNDANCE
scatter_panel(log_totP, mapdata$n_ind_avg, "log(Total phosphorus)", "Total abundance",
              panel_label = "b", x_at = totP_ticks$x_at, x_labels = totP_ticks$x_labels)
scatter_panel(log_area, mapdata$n_ind_avg, "log(Lake area)", "Total abundance",
              x_at = area_ticks$x_at, x_labels = area_ticks$x_labels)
scatter_panel(mapdata$Latitude, mapdata$n_ind_avg, "Latitude", "Total abundance")

# MEAN ABUNDANCE PER SPECIES
scatter_panel(log_totP, mapdata$mean_abundance_sp, "log(Total phosphorus)", "Mean abundance per species",
              panel_label = "c", x_at = totP_ticks$x_at, x_labels = totP_ticks$x_labels)
scatter_panel(log_area, mapdata$mean_abundance_sp, "log(Lake area)", "Mean abundance per species",
              x_at = area_ticks$x_at, x_labels = area_ticks$x_labels)
scatter_panel(mapdata$Latitude, mapdata$mean_abundance_sp, "Latitude", "Mean abundance per species")

# TOTAL VARIANCE
scatter_panel(log_totP, mapdata$sigma_2, "log(Total phosphorus)", "Total variance",
              panel_label = "d", x_at = totP_ticks$x_at, x_labels = totP_ticks$x_labels)
scatter_panel(log_area, mapdata$sigma_2, "log(Lake area)", "Total variance",
              x_at = area_ticks$x_at, x_labels = area_ticks$x_labels)
scatter_panel(mapdata$Latitude, mapdata$sigma_2, "Latitude", "Total variance")

dev.off()
