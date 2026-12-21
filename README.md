# Variation in the sensitivity and resistance of Swedish freshwater communities

R code for the analyses, figures and tables in the article *"Variation in the sensitivity and resistance of Swedish freshwater communities"*.

The analysis uses long-term littoral benthic macroinvertebrate monitoring from Swedish lakes (autumn kick samples, five replicates per sampling event, 1995–2021). For each lake it fits a species abundance distribution (SAD) model with environmental stochasticity and derives **community sensitivity (z)** and **community resistance (I)**. It then relates these to ecological parameters (species richness and abundance), environmental parameters (total phosphorus, lake area, latitude) and the variance components of the SAD.

> **Data are not included** in this repository because of their size. See [Input data](#input-data) for the files the scripts expect and where they come from.

------------------------------------------------------------------------

## Repository layout

```         
<project root>/
├── README.md
├── community_sensitivity.Rproj   # open this first; here() uses it to find the root
├── run_all.R                     # runs the whole pipeline in order
├── code/
│   ├── 00_setup.R                # installs and loads packages, sources functions.R
│   ├── functions.R               # shared functions (SAD model, z and I, plotting)
│   ├── 1_data_prep/              # raw data → analysis dataset
│   ├── 2_estimation/             # SAD models and lake covariates
│   ├── 3_main/                   # main figures, Table 1, statistics in the text
│   ├── 4_supplementary/          # supplementary analysis, figures and tables
│   └── exploration/              # exploratory checks, not part of the pipeline
├── data/                         # not included
│   ├── raw/                      # input files (see Input data)
│   └── processed/                # .rda files written by the scripts
└── results/
    ├── models/                   # model results (.rda)
    ├── figures/
    └── tables/
```

All paths are built with `here::here()` relative to the project root.

## How to run

1.  Put the input files in `data/raw/` (see [Input data](#input-data)).
2.  Open `community_sensitivity.Rproj` in RStudio, or set the working directory to the project root.
3.  Run `run_all.R`. It runs `code/00_setup.R`, creates the output folders and runs the pipeline scripts in order.

You can also run the scripts one by one in the order below, after running `code/00_setup.R` once per session (it also loads the shared functions in `code/functions.R`). Each script loads its inputs from disk and saves its outputs, so you can re-run a later step without re-running the earlier ones, as long as their outputs exist.

------------------------------------------------------------------------

## Pipeline

### 1 Data preparation (`code/1_data_prep/`)

| Script | Input | Output | Purpose |
|------------------|------------------|------------------|------------------|
| `1_1_merge_replicates.R` | `data/raw/Inverts5reps1.xlsx`, `Inverts5reps2.xlsx`, `TaxaNameChanges.xlsx`, `data.rda` | `data/processed/Replicate_Abun_Final_v2.rda` | Merges the two raw replicate files (1995–2012 and 2013–2021), which have different structures and taxonomies. Keeps littoral autumn samples (Sep–Nov) only. Harmonises taxon names to the current nomenclature, removes zero/NA counts, corrects misspelled lake names and keeps only events that follow the five-replicate protocol. Lake IDs come from `data/raw/data.rda` (see [Lake IDs](#lake-ids)). |
| `1_2_taxa_gbif.R` | `Replicate_Abun_Final_v2.rda` | `taxalist_rawdata.rda`, `Replicate_Abun_Final_occurrence_df_v2.rda` | Builds a taxon list, resolves species complexes and adds higher taxonomy manually where needed. Matches the names to the GBIF backbone taxonomy (`rgbif::name_backbone_checklist`) and joins the GBIF taxonomy to the occurrence data. **Needs internet access.** |
| `1_3_taxa_selection.R` | `Replicate_Abun_Final_occurrence_df_v2.rda` | `data_v2.rda` | Keeps species-level records from ten arthropod orders: Araneae, Isopoda, Ephemeroptera, Amphipoda, Megaloptera, Coleoptera, Trichoptera, Odonata, Hemiptera and Plecoptera. |
| `1_4_remove_outliers.R` | `data_v2.rda` | `data_v2_outliers_removed.rda` | Removes four implausibly high counts (likely data-entry errors). Removes three lakes with too little data for reliable SAD estimation. |
| `1_5_sum_replicates.R` | `data_v2_outliers_removed.rda` | `data_countSum.rda` | Sums the five replicates to one count per species and sampling event, so sampling effort is equal across events. This is the analysis dataset. |

All outputs go to `data/processed/`.

### 2 Estimation and lake covariates (`code/2_estimation/`)

| Script | Input | Output | Purpose |
|------------------|------------------|------------------|------------------|
| `2_1_sad_models.R` | `data_countSum.rda` | `results/models/res_tbll_with_diagnostics_reduced_model.rda` | Fits one SAD model per lake. Extracts the variance components, records convergence diagnostics and computes z and I (see [Model](#model)). |
| `2_2_lake_covariates.R` | `data_countSum.rda`, `data/raw/LakeInfo.csv`, `data/raw/tot_P/…`, results from 2_1 | `results/tables/lake_summary_SLU.xlsx`, `data/processed/data_tot_P_*.rda`, `lake_tot_P.rda`, `mapdata_v2.rda` | Adds lake coordinates, lake area and the EU lake ID. Imports and cleans total phosphorus (tot-P) data, averages them over depths per date, then computes the long-term mean and median per lake. Computes the relative variance components and mean abundance per species. `mapdata_v2.rda` is the lake-level table used by all figures and statistics. |

### 3 Main figures, tables and statistics (`code/3_main/`)

| Script | Input | Output | Content |
|------------------|------------------|------------------|------------------|
| `fig_1_map.R` | `mapdata_v2.rda` | `results/figures/fig_1_map.jpg` | Fig. 1: map of the study lakes. |
| `fig_2_sp_acc_curve.R` | `data_countSum.rda` | `results/figures/fig_2_sp_acc_curve_years.jpg` | Fig. 2: Species accumulation curve per lake, by number of years (`vegan::specaccum`). |
| `fig_3_ecol_param.R` | `mapdata_v2.rda` | `results/figures/fig_3_ecol_param.jpg` | Fig. 3: relationships among richness, total abundance, mean abundance per species and total SAD variance. |
| `fig_4_resilience_ecol_param.R` | `mapdata_v2.rda` | `results/figures/fig_4_resilience_ecol_param.jpg` | Fig. 4: z and I against ecological parameters. |
| `fig_5_ecol_envir_param.R` | `mapdata_v2.rda` | `results/figures/fig_5_ecol_envir_param_long.jpg` | Fig. 5: ecological parameters against log tot-P, log lake area and latitude. |
| `table_1_orders.R` | `data_countSum.rda` | object `table_1` | Table 1: species count, number of lakes, and mean and maximum individuals per sample for each order. |
| `results_stats.R` | `mapdata_v2.rda` | console output | Summary statistics and linear models quoted in the Results section: effects of time-series length, ecological and environmental parameters on z and I, and the dominant variance component per lake. |

### 4 Supplementary material (`code/4_supplementary/`)

| Script | Input | Output | Content |
|------------------|------------------|------------------|------------------|
| `estimation_10_20_years.R` | `data_countSum.rda` | `results/models/res_tbll_suppl20.rda`, `res_tbll_suppl10.rda` (`suppl_table.rda`, see note) | Sensitivity to time-series length. Selects lakes sampled annually from 2002 to 2021 (20 years) and refits the models using both the full period and a random 10-year window per lake. A fixed random seed ensures reproducibility across runs. |
| `fig_S_parameter_distr.R` | `mapdata_v2.rda` | `results/figures/fig_hist_z_I_variance.jpg`, `fig_correlation_z_I.jpg` | Distributions of z, I and the variance components, and the z–I correlation. |
| `table_S1_1.R` | `mapdata_v2.rda` | `results/tables/table_S1_1.xlsx` | Table S1.1: lake-level information and estimates. |
| `table_S1_2.R` | `data_countSum.rda` | `results/tables/table_S1_2.xlsx` | Table S1.2: species list with mean and maximum individuals per sample and number of lakes. |
| `table_S2_1.R` | `suppl_table.rda` | `results/tables/table_S2_1.xlsx` | Table S2.1: estimates from the 10- and 20-year time series. |
| `fig_S2_1.R` | `suppl_table.rda`, `res_tbll_suppl10/20.rda` | `results/figures/fig_S2_1_hist_10_20.jpg` | Fig. S2.1: histograms of z and I for 10 versus 20 years, with paired t- and Wilcoxon tests. |
| `fig_S2_2.R` | `suppl_table.rda` | `results/figures/fig_S2_2.jpg` | Fig. S2.2: z and I against ecological parameters for 10 versus 20 years. Mixed models (`lmerTest`) test whether the slopes differ. |
| `fig_S2_3.R` | `suppl_table.rda` | `results/figures/fig_S2_3.jpg` | Fig. S2.3: z and I against variance components for 10 versus 20 years, with mixed-model slope tests. |
| `fig_S4_1_resilience_variance_comp.R` | `mapdata_v2.rda` | `results/figures/fig_S4_1_resilience_variance_comp.jpg` | Fig. S4.1: z and I against total variance and relative variance components. |

### Exploration (`code/exploration/`)

These scripts are not part of the pipeline and `run_all.R` does not run them.

| Script | Purpose |
|------------------------------------|------------------------------------|
| `taxa_exploration.R` | Taxonomic resolution per phylum and order, and over time. Supports restricting the data to Arthropoda and excluding Diptera. |
| `data_exploration.R` | Abundance distribution and inspection of the extreme counts removed in `1_4_remove_outliers.R`. |
| `data_prep_v1.R` | Produces `data/raw/data.rda` from an earlier data version (see [Lake IDs](#lake-ids)). |

------------------------------------------------------------------------

## Model {#model}

For each lake, `fit_sad_lakes()` in `code/functions.R` fits a generalised linear mixed model with `glmmTMB`. It is used by `2_1_sad_models.R` and by `estimation_10_20_years.R`:

``` r
individualCount_tot ~ ou(Year + 0 | species) +   # species-specific response to environmental variation
                      (1 | species) +            # species heterogeneity
                      ou(Year + 0 | Lake)        # common (within-lake) response to environmental variation
family = truncated_poisson(link = "log")
```

`ou()` is an Ornstein–Uhlenbeck (temporally autocorrelated) random effect over years. The truncated Poisson family accounts for zero counts being unobserved.

The estimated parameters are back-transformed to:

| Parameter | Meaning |
|------------------------------------|------------------------------------|
| `beta_0` | Intercept (mean log abundance) |
| `sigma_s2` | Variance of species-specific responses to environmental variation |
| `T_R` | Return time to equilibrium of the species-specific process |
| `sigma_h2` | Species heterogeneity (variance among species) |
| `sigma_c2` | Variance of the common environmental response (among years) |
| `T_R_c` | Return time of the common process |
| `sigma_2` | Total SAD variance, `sigma_s2 + sigma_h2 + sigma_c2` |
| `rel_h2`, `rel_s2`, `rel_c2` | Each component as a proportion of `sigma_2` |

Derived community measures, computed with functions `f_G` and `f_z` (equation 5 in the article):

-   **Sensitivity** `z = f_z(beta_0, sigma_2)`
-   **Resistance** `I = 1 / (n_sp * z)`, where `n_sp` is the number of species recorded in the lake

Other lake-level variables: `n_year` (years sampled), `n_samples` (sampling events), `n_ind` (total individuals), `n_ind_avg` (mean individuals per sampling event, "total abundance" in the figures), `mean_abundance_sp = n_ind_avg / n_sp`, `mean_totP` / `median_totP` (long-term tot-P, µg/L), `Area` (lake area), `Latitude`, `Longitude`.

------------------------------------------------------------------------

## Input data {#input-data}

All input files go in `data/raw/`. All input data used in the analyses are available through Zenodo at doi 10.5281/zenodo.25498376 , along with information on their original sources, appropriate citations, and applicable licences.

| File | Content | Source |
|------------------------|------------------------|------------------------|
| `Inverts5reps1.xlsx` | Replicate kick-sample counts 1995–2012 | Swedish national lake monitoring programme, benthic macroinvertebrates (SLU) |
| `Inverts5reps2.xlsx` | Replicate kick-sample counts 2013–2021 | As above |
| `TaxaNameChanges.xlsx` | Old-to-new taxon name mapping (Dyntaxa) | Data provider |
| `data.rda` | Earlier version of the processed dataset. Used only to assign `LakeID` in `1_1_merge_replicates.R` | Earlier processing (see [Lake IDs](#lake-ids)) |
| `LakeInfo.csv` | Lake name, EU lake ID, coordinates and area | VISS (Water Information System Sweden) |
| `tot_P/slu_mvm_<period>/slu_mvm_Matvarden_Vattenkemi_data.txt` | Total phosphorus, lakes, 1994–2004, 2004–2014, 2014–2022 (tab-separated, UTF-16) | SLU MVM water chemistry database |

The supplementary scripts also read `results/models/suppl_table.rda` from the published run (see `estimation_10_20_years.R` above).

## Software

R (≥ 4.1). `code/00_setup.R` installs and loads all required packages, including `rnaturalearthhires` (from rOpenSci's R-universe, as it is not on CRAN), which `rnaturalearth::ne_countries(scale = "large")` needs. `1_2_taxa_gbif.R` also needs internet access for the GBIF lookup.

------------------------------------------------------------------------

## Lake IDs {#lake-ids}

`1_1_merge_replicates.R` takes the `LakeID` of each lake from `data/raw/data.rda`. That file was made by `code/exploration/data_prep_v1.R` from an earlier version of the processed data (`Replicate_Abun_Final_occurrence_df.rda`). The scripts that created that earlier version are not part of this repository, so `data.rda` is treated as an input file.
