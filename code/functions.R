# Shared functions, sourced by 00_setup.R

# Community sensitivity and resistance ----------------------------------------

# From equation 5 in the article
f_G <- function(x){
  x * dnorm(x) / pnorm(x)
}

# z = sensitivity
f_z <- function(eta, rho2){
  (1 + eta ^ 2 / rho2 + f_G(eta / sqrt(rho2))) /
    (1 + eta ^ 2 / rho2 + f_G(eta / sqrt(rho2) + sqrt(rho2)) + 2 * eta + rho2)
}

# SAD models -------------------------------------------------------------------

# Fits one SAD model per lake and returns the lake-level results (res_tbll)
# together with the last successfully fitted model.
# diagnostics = TRUE also records convergence, pdHess and warnings per lake
# (and silences the warnings); FALSE gives the columns of the supplementary runs.
fit_sad_lakes <- function(dataset, diagnostics = TRUE) {
  
  res_list <- list()
  diagnostics_list <- list()
  last_model <- NULL
  lake_ids <- sort(unique(dataset$LakeID))
  
  for (i in lake_ids) {
    
    warning_message <- NULL
    
    tryCatch({
      
      data_tmp <- dataset %>% 
        filter(LakeID == i)
      
      fit_model <- function() {
        glmmTMB(
          individualCount_tot ~ 
            ou(Year + 0 | species) +          # species-specific response to environmental variation
            (1 | species) +                   # species heterogeneity
            ou(Year + 0 | Lake),              # common (within-lake) response to environmental variation
          data = mutate(data_tmp,
                        Year = numFactor(Year)),
          family = truncated_poisson(link = "log")
        )
      }
      
      if (diagnostics) {
        mod_tmp <- withCallingHandlers(
          fit_model(),
          warning = function(w) {
            warning_message <<- conditionMessage(w)
            invokeRestart("muffleWarning")
          }
        )
      } else {
        mod_tmp <- fit_model()
      }
      last_model <- mod_tmp
      
      # Extract model parameters
      params <- mod_tmp$fit$par
      
      # Number of unmodified parameters (can be 1 to 5)
      num_unmodified <- length(params) - 5
      
      par_tmp <- c(
        params[1:num_unmodified],
        exp(params[(num_unmodified + 1):length(params)])^
          c(2, -1, 2, 2, -1)
      )
      
      names(par_tmp) <- c(
        "beta_0",
        "sigma_s2",
        "T_R",
        "sigma_h2",
        "sigma_c2",
        "T_R_c"
      )
      
      res_df <- as.data.frame(t(par_tmp))
      res_df$lake <- i
      res_df$n_sp <- n_distinct(data_tmp$species)
      
      res_list[[length(res_list) + 1]] <- res_df
      
      # Model diagnostics
      diagnostics_list[[i]] <- data.frame(
        LakeID = i,
        convergence = mod_tmp$fit$convergence,
        pdHess = mod_tmp$sdr$pdHess,
        warning = if (is.null(warning_message)) {
          NA_character_
        } else {
          warning_message
        }
      )
      
      print(i)
      
    }, error = function(e) {
      
      message(
        paste(
          "Error in LakeID:", i, ":", e$message
        )
      )
      
      # Record failed model in diagnostics
      diagnostics_list[[i]] <<- data.frame(
        LakeID = i,
        convergence = NA_integer_,
        pdHess = NA,
        warning = paste("ERROR:", e$message)
      )
    })
  }
  
  # Combine all data frames in the list into a single data frame
  res_tbl <- bind_rows(res_list)
  res_tbl <- as_tibble(res_tbl)
  res_tbl$LakeID <- res_tbl$lake
  if (diagnostics) {
    res_tbl <- left_join(res_tbl, dplyr::bind_rows(diagnostics_list), by = "LakeID")
  }
  
  # Summary info per lake
  data_sum <- dataset %>%
    dplyr::select(-dplyr::any_of("n_year")) %>%
    dplyr::group_by(LakeID) %>%
    dplyr::summarise(n_sp = n_distinct(species),
                     n_year = n_distinct(Year), 
                     n_samples = n_distinct(original_sample),
                     n_ind = sum(individualCount_tot),
                     var_log = var(log(individualCount_tot)),
                     .groups = "drop") %>%
    dplyr::mutate(n_ind_avg = n_ind/n_samples)
  
  # Add summary info, total variance, sensitivity (z) and resistance (I)
  res_tbll <- res_tbl %>%
    left_join(data_sum, by = c("LakeID", "n_sp")) %>% 
    mutate(sigma_2 = sigma_s2 + sigma_h2 + sigma_c2,
           z = f_z(beta_0, sigma_2),
           I = 1 / (n_sp * z))
  
  list(res_tbll = res_tbll, last_model = last_model)
}

# Plotting ---------------------------------------------------------------------

# Adds a linear regression line and its R2 and p-value to the current base plot.
# The text goes in the top-right corner (position = "top"), or bottom-right
# (position = "bottom"), text_y of the plot height from the edge.
add_regression <- function(x, y, line_col = "black", line_type = 1,
                           text_y = 0.08, position = "top") {
  model <- lm(y ~ x)
  
  r2 <- summary(model)$r.squared
  p <- summary(model)$coefficients[2, 4]
  
  if (p < 0.001) {
    label <- bquote(italic(R)^2 == .(sprintf("%.2f", r2)) ~ "," ~
                      italic(p) < 0.001)
  } else {
    label <- bquote(italic(R)^2 == .(sprintf("%.2f", r2)) ~ "," ~
                      italic(p) == .(sprintf("%.3f", p)))
  }
  
  abline(model, lwd = 2, col = line_col, lty = line_type)
  
  usr <- par("usr")
  text_pos_y <- if (position == "top") {
    usr[4] - text_y * (usr[4] - usr[3])
  } else {
    usr[3] + text_y * (usr[4] - usr[3])
  }
  
  text(
    x = usr[2] - 0.02 * (usr[2] - usr[1]),
    y = text_pos_y,
    labels = label,
    pos = 2,
    cex = 0.9,
    col = line_col
  )
}

# Regression with the text in the bottom-right corner (Fig. 2)
add_regression_bottom <- function(x, y) {
  add_regression(x, y, text_y = 0.05, position = "bottom")
}

# Adds the Pearson correlation (r and p-value) to the bottom-right corner
add_correlation <- function(x, y) {
  test <- cor.test(x, y, method = "pearson")
  
  r <- sprintf("%.2f", test$estimate)
  p <- test$p.value
  
  if (p < 0.001) {
    label <- bquote(italic(r) == .(r) ~ "," ~ italic(p) < 0.001)
  } else {
    label <- bquote(italic(r) == .(r) ~ "," ~ 
                      italic(p) == .(sprintf("%.3f", p)))
  }
  
  usr <- par("usr")
  
  text(
    x = usr[2] - 0.02 * (usr[2] - usr[1]),
    y = usr[3] + 0.05 * (usr[4] - usr[3]),
    labels = label,
    pos = 2,
    cex = 0.9
  )
}

# One scatter panel of a multi-panel base-graphics figure: points, axes,
# optional panel letter and a statistic (add_regression by default).
# x_at / x_labels set custom x-axis ticks; ... is passed to plot() (e.g. xlim).
scatter_panel <- function(x, y, xlab, ylab, panel_label = NULL,
                          stats = add_regression, x_at = NULL, x_labels = TRUE, ...) {
  plot(x, y, xaxt = 'n', yaxt = 'n', pch = 19, cex = 0.8,
       xlab = xlab, ylab = ylab, ...)
  if (is.null(x_at)) {
    axis(1, tick = TRUE, labels = TRUE)
  } else {
    axis(1, at = x_at, labels = x_labels)
  }
  axis(2, tick = TRUE, labels = TRUE)
  if (!is.null(panel_label)) {
    mtext(panel_label, side = 3, adj = -0.1, line = 1, font = 1)
  }
  stats(x, y)
}

# Same, with the 10-year (solid) and 20-year (dashed) subsets in one panel
scatter_panel_10_20 <- function(x, y, n_year, xlab, ylab, panel_label = NULL) {
  is_10 <- n_year == 10
  is_20 <- n_year == 20
  plot(x[is_10], y[is_10], 
       xaxt = 'n', yaxt = 'n', pch = 19, cex = 0.8, col = "#69b3a2",
       xlab = xlab, ylab = ylab)
  points(x[is_20], y[is_20], pch = 19, cex = 0.8, col = "#404080")
  axis(1, tick = TRUE, labels = TRUE)
  axis(2, tick = TRUE, labels = TRUE)
  if (!is.null(panel_label)) {
    mtext(panel_label, side = 3, adj = -0.1, line = 1, font = 1)
  }
  add_regression(x[is_10], y[is_10], line_col = "#69b3a2", text_y = 0.08, line_type = 1)
  add_regression(x[is_20], y[is_20], line_col = "#404080", text_y = 0.18, line_type = 2)
}

# Map of Sweden with the study lakes (Fig. 1)
plot_lake_map <- function(mapdata) {
  lakes_sf <- st_as_sf(mapdata, coords = c("Longitude","Latitude"),
                       crs = 4326) # WGS84, decimal degrees
  
  sweden <- ne_countries(
    country = "Sweden",
    scale = "large",
    returnclass = "sf"
  )
  
  ggplot()+
    geom_sf(data = sweden, fill = "lightgrey")+
    geom_sf(data = lakes_sf, color = "black")+
    coord_sf()+
    scale_x_continuous(
      labels = function(x) paste0(x, "\u00b0E"))+
    scale_y_continuous(
      labels = function(x) paste0(x, "\u00b0N"))+
    theme_classic()+
    theme(plot.margin = margin(t = 1,r = 0,b= 1,l = 1,unit = "pt"))
}
