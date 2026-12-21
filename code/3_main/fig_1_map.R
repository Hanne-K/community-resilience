######################################

# Figure 1 Map

######################################

# Load mapdata
load(file = here::here("data","processed","mapdata_v2.rda"))

# Plot single column
jpeg(here::here("results","figures","fig_1_map.jpg"), width = 8, height = 12, units="cm", res=600)

fig_Sweden <- plot_lake_map(mapdata)

fig_Sweden

dev.off()
