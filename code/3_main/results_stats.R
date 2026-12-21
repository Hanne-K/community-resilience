#######################################################

# Statistics reported in the Results section

#######################################################

# Load mapdata
load(file = here::here("data","processed","mapdata_v2.rda"))

# Overall stats on SADs --------------------------------------------------------

# richness
min(mapdata$n_sp)
max(mapdata$n_sp)
sd(mapdata$n_sp)
mean(mapdata$n_sp)

# total abundance
min(mapdata$n_ind_avg)
max(mapdata$n_ind_avg)
sd(mapdata$n_ind_avg)
mean(mapdata$n_ind_avg)

# total sad variance info
min(mapdata$sigma_2)
max(mapdata$sigma_2)
sd(mapdata$sigma_2)
mean(mapdata$sigma_2)


# Effect of timeseries length --------------------------------------------------

## Effect of timeseries length on species richness ----
# lm for number of years and number of species
summary(lm(mapdata$n_sp ~ mapdata$n_year)) 

# lm for number of years and number of individuals sampled
summary(lm(mapdata$n_ind ~ mapdata$n_year))

# Number of species and number of individuals
# This one I will not report, we can refer to figure 2.
summary(lm(mapdata$n_sp ~ mapdata$n_ind, data = mapdata))$r.squared

## Effect of timeseries length on sensitivity and resistance ----

# Sensitivity
summary(lm((mapdata$z)~mapdata$n_year)) # negative, not sign. decrease of -8.341e-05 per year

# Resistance
summary(lm((mapdata$I)~mapdata$n_year)) # negative, sign decrease of -0.0037900
summary(lm((mapdata$I)~mapdata$n_year))$r.squared

# Overall stats on sensitivity and resistance ----------------------------------

# Sensitivity
max(mapdata$z)
min(mapdata$z)
mean(mapdata$z)
sd(mapdata$z)

# Resistance
max(mapdata$I)
min(mapdata$I)
mean(mapdata$I)
sd(mapdata$I)

# Effect of ecological parameters ----------------------------------------------

# Richness
summary(lm((mapdata$z)~mapdata$n_sp)) # not sign
summary(lm((mapdata$I)~mapdata$n_sp)) # sign.


# Mean abundance per sample
summary(lm((mapdata$z)~mapdata$n_ind_avg)) # sign.
summary(lm((mapdata$I)~mapdata$n_ind_avg)) # not sign

# Mean abundance per species
summary(lm((mapdata$z)~mapdata$mean_abundance_sp)) # sign.
summary(lm((mapdata$I)~mapdata$mean_abundance_sp)) # not sign

# Effect of environmental parameters -------------------------------------------

## Effect on sensitivity and resistance
# Latitude
summary(lm((mapdata$z)~mapdata$Latitude)) # not sign.
summary(lm((mapdata$I)~mapdata$Latitude)) # sign.
  #                   Estimate Std. Error t value Pr(>|t|) 
  # (Intercept)      -0.063017   0.084528  -0.746   0.4577  
  # mapdata$Latitude  0.003398   0.001397   2.432   0.0168 *

# Lake area
summary(lm((mapdata$z)~log(mapdata$Area))) # not sign.
summary(lm((mapdata$I)~log(mapdata$Area))) # not sign.

# Total phosphorous
summary(lm((mapdata$z)~log(mapdata$mean_totP))) # sign.
  # Coefficients:
  # Estimate Std. Error t value Pr(>|t|)    
  # (Intercept)             0.246372   0.011084  22.228  < 2e-16 ***
  # log(mapdata$mean_totP) -0.020462   0.004494  -4.553 1.48e-05 ***
summary(lm((mapdata$I)~log(mapdata$mean_totP))) # # not sign.

# Does tot p follow a latitudinal gradient?
summary(lm(log(mapdata$mean_totP)~(mapdata$Latitude))) # sign.
  # decreasing tot p with latitude

# Variance components stats ----------------------------------------------------

# Which component is highest (%) for most lakes?

mapdata$dominant_component <- c("h2", "c2", "s2")[
  max.col(mapdata[, c("rel_h2", "rel_c2", "rel_s2")])
]

table(mapdata$dominant_component)
prop.table(table(mapdata$dominant_component))

# Plot the lakes with lowest h2
# Plot the lakes with highest s2

# Map with the s2-dominated lakes in red
lakes_high_s2 <- st_as_sf(dplyr::filter(mapdata, dominant_component == "s2"),
                          coords = c("Longitude","Latitude"), crs = 4326)

fig_Sweden <- plot_lake_map(mapdata) +
  geom_sf(data = lakes_high_s2, color = "red")

fig_Sweden

# The lakes with high proportion of s2 are among the most northern, all located
# towards the north western border to Norway, with the exception of one lake
# that is located in the central south of Sweden.

# Which one is that?
test <- mapdata %>%
  dplyr::filter(dominant_component == "s2")

# Check total phosphorous against latitude, color by dominant component
ggplot(mapdata, aes(x = Latitude, y = mean_totP, color = dominant_component)) +
  geom_point()

# Lakes sorted by a variable, coloured by dominant component
plot_lakes_sorted <- function(var) {
  ggplot(mapdata, aes(x = reorder(LakeID, .data[[var]]), y = .data[[var]], color = dominant_component)) +
    geom_point() +
    scale_x_discrete(guide = guide_axis(n.dodge = 2)) +
    theme_classic() +
    labs(x = sprintf("reorder(LakeID, %s)", var), y = var)
}

# Arrange lakes by total p, color by dominant component
plot_lakes_sorted("mean_totP")

# Same but median, see the same trend
plot_lakes_sorted("median_totP")

# Against number of species
plot_lakes_sorted("n_sp")
  # not as clear trend

# Number of years sampled
plot_lakes_sorted("n_year")
  # not a clear trend with number of years

# Mean number of individuals per sample
plot_lakes_sorted("n_ind_avg")
  # They are all towards the lower end of mean number of individuals per sample,
  # all under 500 ind per sample (highest 330 ind). Still many other lakes also have this,
  # 34 lakes have mean ab per sample of 330 or lower, so around 30 % of the lakes
test <- mapdata %>%
  dplyr::filter(n_ind_avg < 330)

# Mean abundance per species
plot_lakes_sorted("mean_abundance_sp")
  # also have low mean abundance per species, all have less than 10 individuals per sample.

## Does the role of species heterogeneity change with latitude? ----

# Check the relative h2
summary(lm((mapdata$rel_h2)~mapdata$Latitude)) # sign.

# plot
par(mfrow = c(1, 1), mgp = c(2, 0.5, 0), tck = -0.015, oma = c(1, 1, 1, 0.1), mar = c(3, 3, 1.5, 1))

plot(mapdata$Latitude, mapdata$rel_h2, 
     xaxt = 'n', yaxt = 'n', pch = 19, cex = 0.8,col = "black")
axis(1, tick = TRUE, label = TRUE)  # Top axis ticks
axis(2, tick = TRUE, label = TRUE)
mtext("a", side =  3, adj = -0.1, line = 1, font = 1)
add_regression(mapdata$Latitude, mapdata$rel_h2, 
               line_col = "black", text_y = 0.08, line_type = 1)

# There is a weak decrease, but significant, in the relative contribution of h2 with increasing latitude.

# s2
summary(lm((mapdata$rel_s2)~mapdata$Latitude)) # sign.increase

# c2
summary(lm((mapdata$rel_c2)~mapdata$Latitude)) # sign. increase

# Relationship between S2 and C2 -----------------------------------------------

# 
mean(mapdata$sigma_s2)# 1.090689
mean(mapdata$sigma_c2) # 0.2538518

mean(mapdata$rel_h2) # 0.6722754
mean(mapdata$rel_s2) # 0.2673617
mean(mapdata$rel_c2) # 0.06036286

# Absolute
ggplot(data = mapdata, aes(x = sigma_s2, y = sigma_c2)) +
  geom_point() +
  geom_smooth(method = "lm")+
  coord_cartesian(xlim = c(0, 6), ylim = c(0, 6))
  

summary(lm((mapdata$sigma_c2)~(mapdata$sigma_s2))) 
# Slight significant increase in c2 with increasing s2  
# this is probably heavily influenced by 1 outlier

# Relative
ggplot(data = mapdata, aes(x = rel_s2, y = rel_c2)) +
  geom_point()+
  geom_smooth(method = "lm")+
  coord_cartesian(xlim = c(0, 1), ylim = c(0, 1))

summary(lm((mapdata$rel_c2)~(mapdata$rel_s2))) 
# slight increase but not significant


