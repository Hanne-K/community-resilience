###############################################

# Exploration: abundance distribution and outliers

###############################################

# Investigate the distribution of different parameters

# Look at, using scatter plots or histograms,
# the distribution of resistance, sensitivity, total variance, species heterogeneity etc

# Also look at relationship between sensitivity and resistance with a scatter plot
# not with a linear model

# I also want to plot the general variables
# Distribution of abundance for events, as I suspect there may be a few 
# errors in the dataset

# Choose which dataset version to load
load(here("data","processed","data_v2.rda"))
data <- data_v2

# Abundance outlier check ------------------------------------------------------

# Abundance frequency plot
ab_plot <- ggplot(data = data, aes(x = individualCount)) +
  geom_histogram( color="black", alpha=0.6, position = 'identity', bins = 100) +
  theme_classic()+
  labs(x = "Abundance", y = "Frequency")

max(data$individualCount)

freq_df <- data %>%
  dplyr::group_by(individualCount) %>%
  dplyr::summarise(n_obs = n())

ggplot(data = freq_df, aes(x = individualCount, y = n_obs)) +
  geom_point() +
  theme_classic()

# Almost all have abundance of 1,
# We have a few very high outliers

# List of points to check
# Highest (4848)
sample_check <- "Jutsajaure_2003_9_10" # the highest outlier 4848, event seems ok, likely repeated nr when punching
# Second (3121)
sample_check <- "Krageholmssjön_1995_10_17" # 3121, likely a punching mistake. Other number for the same species are between 145-439. No clear multiplication error.
# Third (2135)
sample_check <- "Stora Envättern_2002_10_9" # likely punching error, others for that species between 3-27
# Fourth (1900)
sample_check <- "Skärgölen_2008_10_20" # looks like multiplication error, 10-100 times higher for several of the occurrences of this species in this event. But! Asellus aquaticus can be very abundant some places.
# Look at all records of this sp at this location.
sub_2 <- data %>%
  dplyr::filter(Lake == "Skärgölen" & species == "Asellus aquaticus")
  # It seems to generally be abundant at the location. Would only remove the one big outlier (1900)

# Fifth and sixth (1300 and 1200) AND 9,12 and 15 
sample_check <- "Havgårdssjön_2011_11_7" # Here Caenis luctuosa seems to have been multiplied with 10-100. All round numbers
# Check all
sub_3 <- data %>%
  dplyr::filter(Lake == "Havgårdssjön" & species == "Caenis luctuosa")
  # This one is not as obviously an error. Overall high abundances of this species. Would be careful with removing the outliers.


# Look specifically at outliers and their original sampling events
sub_1 <- data %>%
  dplyr::filter(original_sample == sample_check)

# Suggestion: remove only the 4 highest values. A closer inspection support that these may be the result of punching errors and not real observations.



