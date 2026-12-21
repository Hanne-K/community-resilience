######################################

# 2_1 SAD models

######################################

## Load correct file
load(file = here::here("data","processed","data_countSum.rda"))
  # 29838 observations

# SAD without observational effect ---------------------------------------------

# One model per lake, with diagnostics (convergence, pdHess, warnings).
# Also computes community sensitivity (z) and resistance (I); see functions.R.
sad <- fit_sad_lakes(dataset = data_countSum, diagnostics = TRUE)
res_tbll <- sad$res_tbll
mod_tmp <- sad$last_model

# Double check that the theta parameters are as expected, now that the model
# does not include the observational effect
VarCorr(mod_tmp)
mod_tmp$fit$par

# Save df from simplified model
save(res_tbll,file = here::here("results","models","res_tbll_with_diagnostics_reduced_model.rda"))

# Parameter definitions:
# beta_0 = intercept
# I = community resistance
# n_sp = number of species recorded in that lake?
# sigma_2 = total variance
# sigma_c2 = among-years variation
# sigma_h2 = among-species variation (species heterogeneity)
# sigma_s2 = species-specific response to environmental effects
# T_R = return time to equilibrium, related to gamma?
# T_R_c = related to gamma_c, return time to equilibrium for common response?
# z = community sensitivity
