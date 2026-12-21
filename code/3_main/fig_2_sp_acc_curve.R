###############################################

# Figure 2 species accumulation curves

###############################################

# Create a rarefaction curve, one per lake, to see how the number of species
# found is related to the sampling effort.
# We do this because we have varying number of years sampled.

## Load file
load(here("data","processed","data_countSum.rda"))

# Functions --------------------------------------------------------------------

# Species accumulation curve per lake (vegan::specaccum, random sample order).
# id_cols are the columns of comm to drop before specaccum.
accum_by_lake <- function(comm, id_cols) {
  accum_list <- by(comm, comm$Lake, function(x) {
    vegan::specaccum(x[,-id_cols], method="random")
  })

  accum_df <- do.call(rbind, lapply(names(accum_list), function(name) {
    acc <- accum_list[[name]]
    data.frame(
      sites = acc$sites,
      richness = acc$richness,
      sd = acc$sd,
      Locality = name
    )
  }))

  accum_df$Locality <- as.factor(accum_df$Locality)
  accum_df
}

plot_accum <- function(accum_df, xlab, vline_col) {
  ggplot(accum_df, aes(x = sites, y = richness, group = Locality)) +
    geom_line(linewidth = 0.5, color = "black") +
    scale_x_continuous(breaks = c(0,5,10,15,20,25,30),
                       expand = expansion(add = c(1,3)))+
    labs(x = xlab, y = "Species richness") +
    geom_vline(xintercept = 9, color = vline_col, linetype = "dashed", linewidth = 1)+
    theme_classic(base_size = 12) +
    theme(legend.position = "none")
}

# Figure: fig_sp_acc_curve years -----------------------------------------------

# Community matrix: one row per lake and year
comm_2 <- data_countSum %>%
  dplyr::group_by(Lake,Year,scientificName) %>%
  dplyr::summarise(abundance = sum(individualCount_tot), .groups = "drop") %>%
  pivot_wider(
    names_from = scientificName,
    values_from = abundance,
    values_fill = 0
  )

accum_df <- accum_by_lake(comm_2, id_cols = c(1,2))

fig_sp_acc_curve <- plot_accum(accum_df, "Number of years", "darkred")

# Save figure
jpeg(here::here("results","figures","fig_2_sp_acc_curve_years.jpg"),
     width = 110, height = 80, units="mm", res=600)

fig_sp_acc_curve

dev.off()
