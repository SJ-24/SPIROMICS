library(MASS)
library(dplyr)
library(purrr)
library(flextable)
library(tibble)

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

# ============================================================
# 1. Prepare analysis dataset
# ============================================================

# Use the same complete-case sample for all three models
analysis_data <- COPD_smoker_data %>%
  filter(
    complete.cases(
      PEX_HCUDRUG_1_YEAR_AFT,
      PSS,
      HDS_DEPRESSIONSCORE_V5,
      HDS_ANXIETYSCORE_V5,
      AGESSP,
      GENDER,
      prior_exac_category,
      NUM_DAYS_AFTER
    ),
    NUM_DAYS_AFTER > 0
  )

# ============================================================
# 2. Stage 1: Residualize PSS
# ============================================================

# Model 1: Adjust PSS for both depression and anxiety
stress_model1 <- lm(
  PSS ~ HDS_DEPRESSIONSCORE_V5 + HDS_ANXIETYSCORE_V5,
  data = analysis_data
)

# Model 2: Adjust PSS for depression only
stress_model2 <- lm(
  PSS ~ HDS_DEPRESSIONSCORE_V5,
  data = analysis_data
)

# Model 3: Adjust PSS for anxiety only
stress_model3 <- lm(
  PSS ~ HDS_ANXIETYSCORE_V5,
  data = analysis_data
)

# Extract residuals
analysis_data$PSS_resid_M1 <- residuals(stress_model1)
analysis_data$PSS_resid_M2 <- residuals(stress_model2)
analysis_data$PSS_resid_M3 <- residuals(stress_model3)

# ============================================================
# 3. Stage 2: Fit negative binomial regression
# ============================================================

formulas_resid <- list(
  Model1 = PEX_HCUDRUG_1_YEAR_AFT ~
    PSS_resid_M1 + AGESSP + GENDER +
    prior_exac_category + offset(log(NUM_DAYS_AFTER)),

  Model2 = PEX_HCUDRUG_1_YEAR_AFT ~
    PSS_resid_M2 + AGESSP + GENDER +
    prior_exac_category + offset(log(NUM_DAYS_AFTER)),

  Model3 = PEX_HCUDRUG_1_YEAR_AFT ~
    PSS_resid_M3 + AGESSP + GENDER +
    prior_exac_category + offset(log(NUM_DAYS_AFTER))
)

COPD_HCUDRUG_resid_models <- lapply(
  formulas_resid,
  function(f) glm.nb(f, data = analysis_data)
)

# ============================================================
# 4. Extract IRR, 95% CI, and P-values
# ============================================================

get_model_results <- function(model) {

  count_coef <- coef(summary(model))

  # Wald 95% CI
  lower <- count_coef[, "Estimate"] -
    1.96 * count_coef[, "Std. Error"]

  upper <- count_coef[, "Estimate"] +
    1.96 * count_coef[, "Std. Error"]

  tibble(
    Variable = rownames(count_coef),

    IRR_CI = paste0(
      sprintf("%.2f", exp(count_coef[, "Estimate"])),
      "\n(",
      sprintf("%.2f", exp(lower)),
      ", ",
      sprintf("%.2f", exp(upper)),
      ")"
    ),

    P_value = ifelse(
      count_coef[, "Pr(>|z|)"] < 0.001,
      "<0.001",
      sprintf("%.3f", count_coef[, "Pr(>|z|)"])
    ),

    P_numeric = count_coef[, "Pr(>|z|)"]
  ) %>%
    filter(Variable != "(Intercept)")
}

# Extract model results
count_results <- lapply(
  COPD_HCUDRUG_resid_models,
  get_model_results
)

# Rename PSS residual coefficients to a common name
count_results <- lapply(count_results, function(df) {
  df$Variable[grepl("^PSS_resid_", df$Variable)] <- "Residual_PSS"
  df
})

# ============================================================
# 5. Merge results across models
# ============================================================

nmodel <- length(COPD_HCUDRUG_resid_models)

n_obs <- sapply(
  COPD_HCUDRUG_resid_models,
  nobs
)

AIC_vals <- sapply(
  COPD_HCUDRUG_resid_models,
  AIC
)

# McFadden's pseudo-R² for negative binomial models
pseudo_r2 <- function(model) {
  null_model <- update(model, . ~ 1)
  1 - as.numeric(logLik(model)) / as.numeric(logLik(null_model))
}

R2_vals <- sapply(COPD_HCUDRUG_resid_models, pseudo_r2)

# Deviance R² for negative binomial models
deviance_r2 <- function(model) {
  null_model <- update(model, . ~ 1)
  1 - deviance(model) / deviance(null_model)
}

deviance_R2_vals <- sapply(COPD_HCUDRUG_resid_models, deviance_r2)

# Rename columns with model suffix
count_results <- map2(
  count_results,
  seq_along(count_results),
  function(df, i) {
    df %>%
      rename_with(
        ~ paste0(.x, "_M", i),
        -Variable
      )
  }
)

# Merge by Variable
results_df <- reduce(
  count_results,
  full_join,
  by = "Variable"
)

# Assign readable variable labels
results_df$Variable <- recode(
  results_df$Variable,
  "Residual_PSS" = "Perceived Stress\n(Residualized)",
  "AGESSP" = "Age",
  "GENDER" = "Sex",
  "prior_exac_category" = "Prior frequent exacerbation history"
)

# Reorder variables
results_df <- results_df %>%
  mutate(
    Variable = factor(
      Variable,
      levels = c(
        "Perceived Stress\n(Residualized)",
        "Age",
        "Sex",
        "Prior frequent exacerbation history"
      )
    )
  ) %>%
  arrange(Variable) %>%
  mutate(Variable = as.character(Variable))

# ============================================================
# 6. Construct flextable body
# ============================================================

# Keep numerical p-values for significance formatting
p_numeric <- lapply(
  seq_len(nmodel),
  function(i) results_df[[paste0("P_numeric_M", i)]]
)

# Remove numerical p-value columns from display
results_df <- results_df %>%
  select(-starts_with("P_numeric"))

# Ensure column order
results_df <- results_df %>%
  select(
    Variable,
    IRR_CI_M1, P_value_M1,
    IRR_CI_M2, P_value_M2,
    IRR_CI_M3, P_value_M3
  )

# Add AIC row
AIC_row <- data.frame(
  Variable = "AIC",
  IRR_CI_M1 = sprintf("%.1f", AIC_vals[1]),
  P_value_M1 = "",
  IRR_CI_M2 = sprintf("%.1f", AIC_vals[2]),
  P_value_M2 = "",
  IRR_CI_M3 = sprintf("%.1f", AIC_vals[3]),
  P_value_M3 = ""
)

R2_row <- data.frame(
  Variable = "R² (McFadden)",
  IRR_CI_M1 = sprintf("%.3f", R2_vals[1]),
  P_value_M1 = "",
  IRR_CI_M2 = sprintf("%.3f", R2_vals[2]),
  P_value_M2 = "",
  IRR_CI_M3 = sprintf("%.3f", R2_vals[3]),
  P_value_M3 = ""
)

deviance_R2_row <- data.frame(
  Variable = "R² (Deviance)",
  IRR_CI_M1 = sprintf("%.3f", deviance_R2_vals[1]),
  P_value_M1 = "",
  IRR_CI_M2 = sprintf("%.3f", deviance_R2_vals[2]),
  P_value_M2 = "",
  IRR_CI_M3 = sprintf("%.3f", deviance_R2_vals[3]),
  P_value_M3 = ""
)

results_df <- bind_rows(results_df, R2_row, deviance_R2_row, AIC_row)

# Add model labels and column labels
model_labels <- c(
  paste0("Model 1: Depression + Anxiety (n=", n_obs[1], ")"),
  paste0("Model 2: Depression (n=", n_obs[2], ")"),
  paste0("Model 3: Anxiety (n=", n_obs[3], ")")
)

header_row1 <- as.list(
  c("Variable", rep(model_labels, each = 2))
)

header_row2 <- as.list(
  c(
    "",
    rep(c("IRR (95% CI)", "P-value"), times = nmodel)
  )
)

names(header_row1) <- names(results_df)
names(header_row2) <- names(results_df)

results_df <- bind_rows(
  as_tibble(header_row1),
  as_tibble(header_row2),
  results_df
)

# ============================================================
# 7. Create flextable
# ============================================================

typology_header <- data.frame(
  col_keys = colnames(results_df),
  what = rep(
    "Total Exacerbations (Residual Analysis)",
    ncol(results_df)
  ),
  stringsAsFactors = FALSE
)

ft <- flextable(results_df) %>%
  set_header_df(
    mapping = typology_header,
    key = "col_keys"
  ) %>%
  merge_h(part = "header") %>%
  merge_h(i = 1, part = "body") %>%
  bold(i = 1:2, part = "body") %>%
  bold(part = "header") %>%
  bg(bg = "#EEEEEE", part = "header") %>%
  theme_box() %>%
  align(align = "center", part = "all")

# Bold significant results
# First two body rows are model labels and column labels
for (i in seq_len(nmodel)) {

  irr_col <- paste0("IRR_CI_M", i)
  p_col <- paste0("P_value_M", i)

  sig_idx <- which(
    !is.na(p_numeric[[i]]) &
      p_numeric[[i]] < 0.05
  ) + 2

  if (length(sig_idx) > 0) {
    ft <- ft %>%
      bold(i = sig_idx, j = irr_col, part = "body") %>%
      bold(i = sig_idx, j = p_col, part = "body")
  }
}

ft <- ft %>%
  font(fontname = "Times New Roman", part = "all") %>%
  fontsize(size = 6, part = "all") %>%
  autofit()

ft
