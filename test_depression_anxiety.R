library(MASS)
library(dplyr)
library(purrr)
library(flextable)
data <- read.csv("../SSPbuild.csv")

data$Group <- recode(data$Group,
                     "COPD Low Stress" = "Low Stress COPD",
                     "COPD High Stress" = "High Stress COPD",
                     "Smokers without COPD High Stress" = "High Stress TEPS",
                     "Smokers without COPD Low Stress" = "Low Stress TEPS")

data$DEM4[data$DEM4 == 6] = NA

# define a new variable: PRIOR EXAC CATEGORY
data$prior_exac_category = ifelse(data$PEX_HCUDRUG_1_YEAR_BEF >= 2 | data$PEX_SEVERE_1_YEAR_BEF >= 1, 1, 0)

data$PSS_group = ifelse(data$PSS_group == "High Stress (PSS 14-40)", 1, 0)

data$Depression_group = ifelse(data$HDS_DEPRESSIONSCORE_V5 >= 8, 1, 0)
data$Anxiety_group = ifelse(data$HDS_ANXIETYSCORE_V5 >= 8, 1, 0)

COPD_smoker_data <- subset(data, Group == "Low Stress COPD" |
                             Group == "High Stress COPD" |
                             Group == "High Stress TEPS" |
                             Group == "Low Stress TEPS")
COPD_data <- subset(data, Group == "Low Stress COPD" |
                      Group == "High Stress COPD")
Smokers_data <- subset(data, Group == "Low Stress TEPS" |
                         Group == "High Stress TEPS")


get_model_results <- function(model) {
  count_coef <- coef(summary(model))[, ]
  count_ci <- confint(model)[, ]

  tibble(
    Variable = rownames(count_coef),
    OR_CI = paste0(round(exp(count_coef[, "Estimate"]), 2),
                   "\n(", round(exp(count_ci[, 1]), 2), ", ", round(exp(count_ci[, 2]), 2), ")"),
    P_value = ifelse(count_coef[, "Pr(>|z|)"] < 0.005, "<0.001", sprintf("%.2f", count_coef[, "Pr(>|z|)"]))
  )[-1,]
}

# Define model formulas (as actual formula objects, not strings)
formulas <- list(
  unadjusted_model1 = as.formula(PEX_HCUDRUG_1_YEAR_AFT ~ PSS + offset(log(NUM_DAYS_AFTER))),
  unadjusted_model2 = as.formula(PEX_HCUDRUG_1_YEAR_AFT ~ AGESSP + offset(log(NUM_DAYS_AFTER))),
  unadjusted_model3 = as.formula(PEX_HCUDRUG_1_YEAR_AFT ~ GENDER + offset(log(NUM_DAYS_AFTER))),
  # adjusted_model = as.formula(PEX_HCUDRUG_1_YEAR_AFT ~ PSS + AGESSP + GENDER+ offset(log(NUM_DAYS_AFTER))),
  adjusted_model2 = as.formula(PEX_HCUDRUG_1_YEAR_AFT ~ PSS + AGESSP + GENDER + prior_exac_category + offset(log(NUM_DAYS_AFTER))),
  adjusted_model2d = as.formula(PEX_HCUDRUG_1_YEAR_AFT ~ PSS + AGESSP + GENDER + prior_exac_category + Depression_group + offset(log(NUM_DAYS_AFTER))),
  adjusted_model2a = as.formula(PEX_HCUDRUG_1_YEAR_AFT ~ PSS + AGESSP + GENDER + prior_exac_category + Anxiety_group + offset(log(NUM_DAYS_AFTER))),
  adjusted_model3 = as.formula(PEX_HCUDRUG_1_YEAR_AFT ~ PSS + AGESSP + GENDER + prior_exac_category + DEM4 + offset(log(NUM_DAYS_AFTER)))
)

# Fit models
COPD_HCUDRUG_NB_models <- lapply(formulas, function(f) glm.nb(f, data = COPD_smoker_data))


nmodel <- length(COPD_HCUDRUG_NB_models)

# Get number of observations for each model
n_obs <- sapply(COPD_HCUDRUG_NB_models, function(m) nrow(model.frame(m)))

# Extract and merge results
count_results <- lapply(COPD_HCUDRUG_NB_models, get_model_results)
AIC_vals <- round(sapply(COPD_HCUDRUG_NB_models, AIC), 1)

# McFadden's pseudo-R² for negative binomial models
pseudo_r2 <- function(model) {
  null_model <- update(model, . ~ 1)
  1 - as.numeric(logLik(model)) / as.numeric(logLik(null_model))
}

R2_vals <- round(sapply(COPD_HCUDRUG_NB_models, pseudo_r2), 3)

# Deviance R² for negative binomial models
deviance_r2 <- function(model) {
  null_model <- update(model, . ~ 1)
  1 - deviance(model) / deviance(null_model)
}

deviance_R2_vals <- round(sapply(COPD_HCUDRUG_NB_models, deviance_r2), 3)

# Merge by Variable
results_df <- reduce(seq_along(count_results), function(df, i) {
  suffix <- paste0("_M", i)
  count_results[[i]] <- rename_with(count_results[[i]], ~ paste0(., suffix), -Variable)
  if (i == 1) count_results[[i]] else full_join(df, count_results[[i]], by = "Variable")
}, .init = count_results[[1]])

results_df$Variable <- c("Perceived Stress \n (Continuous)", "Age", "Sex", "Prior frequent exacerbation history", "Depression", "Anxiety", "Income")

# Convert to data.frame for flextable
results_df <- as.data.frame(results_df)
# ---- Add AIC row ----
AIC_row <- c(
  "AIC",
  as.vector(rbind(AIC_vals, rep("", nmodel)))
)

R2_row <- c(
  "R² (McFadden)",
  as.vector(rbind(R2_vals, rep("", nmodel)))
)

deviance_R2_row <- c(
  "R² (Deviance)",
  as.vector(rbind(deviance_R2_vals, rep("", nmodel)))
)

results_df <- rbind(results_df, R2_row, deviance_R2_row, AIC_row)

model_labels <- paste0("Model ", seq_along(COPD_HCUDRUG_NB_models), " (n=", n_obs, ")")
results_df <- rbind(c("Variable", rep(model_labels, each = 2)),
                    c(NA, rep(c("IRR (95% CI)", "P-value"), times = nmodel)),
                    results_df)

typology_header = data.frame(
  col_keys = colnames(results_df),
  what = rep("Total Exacerbations",2*nmodel + 1),
  stringsAsFactors = FALSE )

# Create flextable
ft <- flextable(results_df) %>%
  set_header_df(mapping = typology_header, key = "col_keys") %>%
  merge_h(part = "header") %>%
  merge_h(i = c(1)) %>%
  bold(i = c(1), part = "body") %>%
  bold(part = "header") %>%
  bg(bg="#EEEEEE", part = "header") %>%
  theme_box() %>%
  align(align = "center",part = "all")

for (i in 1:nmodel) {
  p_col <- paste0("P_value_M", i)
  or_col <- paste0("OR_CI_M", i)

  sig_idx <- which(as.numeric(gsub("<", "", results_df[[p_col]])) <= 0.05)

  ft <- ft %>%
    bold(i = sig_idx, j = or_col, part = "body") %>%
    bold(i = sig_idx, j = p_col, part = "body")
}


ft <- ft %>% font(fontname = "Times New Roman",part = "all") %>%
  fontsize(size = 6, part = "all") %>%
  autofit()

ft
