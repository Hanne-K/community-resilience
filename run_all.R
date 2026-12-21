# Runs the full analysis pipeline in order.
# Open the .Rproj file first (or set the working directory to the project root).
# Known issues that affect this run are listed in known_bugs/README.md.

source("code/00_setup.R")

for (d in c("data/processed", "results/models", "results/figures", "results/tables")) {
  dir.create(here::here(d), recursive = TRUE, showWarnings = FALSE)
}

scripts <- c(
  # 1 Data preparation
  "1_data_prep/1_1_merge_replicates.R",
  "1_data_prep/1_2_taxa_gbif.R",          # needs internet (GBIF)
  "1_data_prep/1_3_taxa_selection.R",
  "1_data_prep/1_4_remove_outliers.R",
  "1_data_prep/1_5_sum_replicates.R",
  # 2 Estimation and lake covariates
  "2_estimation/2_1_sad_models.R",
  "2_estimation/2_2_lake_covariates.R",
  # 3 Main figures, tables and statistics
  "3_main/fig_1_map.R",
  "3_main/fig_2_sp_acc_curve.R",
  "3_main/fig_3_ecol_param.R",
  "3_main/fig_4_resilience_ecol_param.R",
  "3_main/fig_5_ecol_envir_param.R",
  "3_main/table_1_orders.R",
  "3_main/results_stats.R",
  # 4 Supplementary material
  # estimation_10_20_years.R draws random 10-year windows and does not
  # overwrite results/models/suppl_table.rda, which the S2 scripts read.
  "4_supplementary/estimation_10_20_years.R",
  "4_supplementary/fig_S_parameter_distr.R",
  "4_supplementary/table_S1_1.R",
  "4_supplementary/table_S1_2.R",
  "4_supplementary/table_S2_1.R",
  "4_supplementary/fig_S2_1.R",
  "4_supplementary/fig_S2_2.R",
  "4_supplementary/fig_S2_3.R",
  "4_supplementary/fig_S4_1_resilience_variance_comp.R"
)

# print.eval = TRUE prints top-level values as when running the scripts line by
# line. Without it, the ggplot figures written with jpeg() would be empty.
for (s in scripts) {
  message("Running ", s)
  source(here::here("code", s), print.eval = TRUE)
}
