##############################################################

# Supplementary figure S4.1 Resilience and variance components

##############################################################

# Load mapdata
load(file = here::here("data","processed","mapdata_v2.rda"))

# Figure 5 ---------------------------------------------------------------------

# z and I vs variance & variance components

ylab_z <- expression(Community~sensitivity~(italic(z)))
ylab_I <- expression(Community~resistance~(italic(I)))

# Combined figure
jpeg(here::here("results","figures","fig_S4_1_resilience_variance_comp.jpg"),
     width = 110, height = 170, units="mm", res=600)

par(mfrow = c(4, 2), mgp = c(2, 0.5, 0), tck = -0.015, oma = c(1, 1, 1, 0.1), mar = c(3, 3, 1.5, 1))

scatter_panel(mapdata$sigma_2, mapdata$z, "Total variance", ylab_z, panel_label = "a")
scatter_panel(mapdata$sigma_2, mapdata$I, "Total variance", ylab_I, panel_label = "b")

scatter_panel(mapdata$rel_h2*100, mapdata$z, "% Species heterogeneity", ylab_z, panel_label = "c")
scatter_panel(mapdata$rel_h2*100, mapdata$I, "% Species heterogeneity", ylab_I, panel_label = "d")

scatter_panel(mapdata$rel_s2*100, mapdata$z, "% Species-specific env. effects", ylab_z, panel_label = "e")
scatter_panel(mapdata$rel_s2*100, mapdata$I, "% Species-specific env. effects", ylab_I, panel_label = "f")

scatter_panel(mapdata$rel_c2*100, mapdata$z, "% Common env. effects", ylab_z, panel_label = "g")
scatter_panel(mapdata$rel_c2*100, mapdata$I, "% Common env. effects", ylab_I, panel_label = "h")

dev.off()
