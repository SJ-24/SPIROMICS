# Spiromics-Exacerbation-Tables.Rmd Model Summary

## Purpose

- This file summarizes the model-definition code in `Spiromics-Exacerbation-Tables.Rmd`, focusing on outcomes, covariates, and which tables/figures use each model.
- Line numbers below refer to `Spiromics-Exacerbation-Tables.Rmd`.

## Notes

- `prior_exac_category` is defined earlier in the file and is the prior exacerbation history covariate used in most adjusted models.
- `DEM4` is used as an income covariate in sensitivity analyses or sensitivity-adjusted models.
- Several `PEX_TOT_1_YEAR_AFT` model definitions are commented out and are not used in the current output.

## 1. Logistic Regression Models for Future Exacerbation Occurrence

### 1A. COPD Treated Exacerbations Logistic Models

- Definition lines: 215-228
- Object: `COPD_HCUDRUG_logit_models`
- Cohort: `COPD_data`
- Outcome: `ifelse(PEX_HCUDRUG_1_YEAR_AFT > 0, 1, 0)` = any treated exacerbation in the following 12 months
- Models/covariates:
  - `unadjusted_model1`: `PSS`
  - `unadjusted_model2`: `AGESSP`
  - `unadjusted_model3`: `GENDER`
  - `adjusted_model2`: `PSS + AGESSP + GENDER + prior_exac_category + NUM_DAYS_AFTER`
  - `adjusted_model3`: `PSS + AGESSP + GENDER + prior_exac_category + NUM_DAYS_AFTER + DEM4`
- Used for:
  Figure 4, Model 1 and Model 2 only (lines 281-354; uses `unadjusted_model1` and `adjusted_model2`)
  Supplemental Table 2a (lines 1154-1248; unadjusted only)
  Supplemental Table 3 (lines 1350-1425; all models in the list)

### 1B. COPD Severe Exacerbations Logistic Models

- Definition lines: 230-243
- Object: `COPD_SEVERE_logit_models`
- Cohort: `COPD_data`
- Outcome: `ifelse(PEX_SEVERE_1_YEAR_AFT > 0, 1, 0)` = any severe exacerbation in the following 12 months
- Models/covariates:
  - `unadjusted_model1`: `PSS`
  - `unadjusted_model2`: `AGESSP`
  - `unadjusted_model3`: `GENDER`
  - `adjusted_model2`: `PSS + AGESSP + GENDER + prior_exac_category + NUM_DAYS_AFTER`
  - `adjusted_model3`: `PSS + AGESSP + GENDER + prior_exac_category + NUM_DAYS_AFTER + DEM4`
- Used for:
  Figure 4, Model 1 and Model 2 only (lines 281-354; uses `unadjusted_model1` and `adjusted_model2`)
  Supplemental Table 2a (lines 1154-1248; unadjusted only)
  Logistic severe exacerbation table immediately after Supplemental Table 3 (lines 1428-1503; all models in the list)

### 1C. Tobacco-Exposed Without COPD Treated Exacerbations Logistic Models

- Definition lines: 256-264
- Object: `Smokers_HCUDRUG_logit_models`
- Cohort: `Smokers_data`
- Outcome: `ifelse(PEX_HCUDRUG_1_YEAR_AFT > 0, 1, 0)`
- Models/covariates:
  - `unadjusted_model1`: `PSS`
  - `adjusted_model`: `PSS + AGESSP + GENDER + prior_exac_category + NUM_DAYS_AFTER`
- Used for:
  Supplemental Table 2a (lines 1186-1248; unadjusted only)

### 1D. Tobacco-Exposed Without COPD Severe Exacerbations Logistic Models

- Definition lines: 266-274
- Object: `Smokers_SEVERE_logit_models`
- Cohort: `Smokers_data`
- Outcome: `ifelse(PEX_SEVERE_1_YEAR_AFT > 0, 1, 0)`
- Models/covariates:
  - `unadjusted_model1`: `PSS`
  - `adjusted_model`: `PSS + AGESSP + GENDER + prior_exac_category + NUM_DAYS_AFTER`
- Used for:
  Supplemental Table 2a (lines 1186-1248; unadjusted only)

## 2. Negative Binomial Models for Future Exacerbation Counts

### 2A. COPD Treated Exacerbations Negative Binomial Models

- Definition lines: 370-381
- Object: `COPD_HCUDRUG_NB_models`
- Cohort: `COPD_data`
- Outcome: `PEX_HCUDRUG_1_YEAR_AFT` = count of treated exacerbations in the following 12 months
- Offset: `offset(log(NUM_DAYS_AFTER))`
- Models/covariates:
  - `unadjusted_model1`: `PSS + offset(log(NUM_DAYS_AFTER))`
  - `unadjusted_model2`: `AGESSP + offset(log(NUM_DAYS_AFTER))`
  - `unadjusted_model3`: `GENDER + offset(log(NUM_DAYS_AFTER))`
  - `adjusted_model2`: `PSS + AGESSP + GENDER + prior_exac_category + offset(log(NUM_DAYS_AFTER))`
  - `adjusted_model3`: `PSS + AGESSP + GENDER + prior_exac_category + DEM4 + offset(log(NUM_DAYS_AFTER))`
- Used for:
  Figure 5, Model 1 and Model 2 only (lines 428-505; uses `unadjusted_model1` and `adjusted_model2`)
  Supplemental Table 2b (lines 1251-1345; unadjusted only)
  Supplemental Table 5 (lines 1507-1583; all models in the list)
  Appendix A Vuong comparison against ZINB (lines 1668-1673; compares ZINB to `adjusted_model2`)

### 2B. COPD Severe Exacerbations Negative Binomial Models

- Definition lines: 383-394
- Object: `COPD_SEVERE_NB_models`
- Cohort: `COPD_data`
- Outcome: `PEX_SEVERE_1_YEAR_AFT` = count of severe exacerbations in the following 12 months
- Offset: `offset(log(NUM_DAYS_AFTER))`
- Models/covariates:
  - `unadjusted_model1`: `PSS + offset(log(NUM_DAYS_AFTER))`
  - `unadjusted_model2`: `AGESSP + offset(log(NUM_DAYS_AFTER))`
  - `unadjusted_model3`: `GENDER + offset(log(NUM_DAYS_AFTER))`
  - `adjusted_model2`: `PSS + AGESSP + GENDER + prior_exac_category + offset(log(NUM_DAYS_AFTER))`
  - `adjusted_model3`: `PSS + AGESSP + GENDER + prior_exac_category + DEM4 + offset(log(NUM_DAYS_AFTER))`
- Used for:
  Figure 5, Model 1 and Model 2 only (lines 428-505; uses `unadjusted_model1` and `adjusted_model2`)
  Supplemental Table 2b (lines 1251-1345; unadjusted only)
  Negative binomial severe exacerbation table immediately after Supplemental Table 5 (lines 1587-1663; all models in the list)

### 2C. Tobacco-Exposed Without COPD Treated Exacerbations Negative Binomial Models

- Definition lines: 405-412
- Object: `Smokers_HCUDRUG_NB_models`
- Cohort: `Smokers_data`
- Outcome: `PEX_HCUDRUG_1_YEAR_AFT`
- Offset: `offset(log(NUM_DAYS_AFTER))`
- Models/covariates:
  - `unadjusted_model1`: `PSS + offset(log(NUM_DAYS_AFTER))`
  - `adjusted_model`: `PSS + AGESSP + GENDER + prior_exac_category + offset(log(NUM_DAYS_AFTER))`
- Used for:
  Supplemental Table 2b (lines 1283-1345; unadjusted only)

### 2D. Tobacco-Exposed Without COPD Severe Exacerbations Negative Binomial Models

- Definition lines: 414-421
- Object: `Smokers_SEVERE_NB_models`
- Cohort: `Smokers_data`
- Outcome: `PEX_SEVERE_1_YEAR_AFT`
- Offset: `offset(log(NUM_DAYS_AFTER))`
- Models/covariates:
  - `unadjusted_model1`: `PSS + offset(log(NUM_DAYS_AFTER))`
  - `adjusted_model`: `PSS + AGESSP + GENDER + prior_exac_category + offset(log(NUM_DAYS_AFTER))`
- Used for:
  Supplemental Table 2b (lines 1283-1345; unadjusted only)

## 3. Symptom Models

### 3A. Main Symptom Models for Table 2

- Definition lines: 514-617
- Output: Table 2 (starts at line 512)
- Cohorts: `COPD_data` and `Smokers_data`
- Shared covariates in all four models: `PSS + AGESSP + GENDER + prior_exac_category`
- Outcomes:
  `COPDSCORE_SSP` via linear regression (`lm`) for CAT score
  `ifelse(COPDSCORE_SSP >= 10, 1, 0)` via logistic regression (`glm`) for CAT >= 10
  `SGR_TOTALSCORE_V5_A` via linear regression (`lm`) for SGRQ score
  `ifelse(MRC1_V5 >= 2, 1, 0)` via logistic regression (`glm`) for MMRC >= 2
- Used for:
  Table 2 only

### 3B. Sensitivity-Analysis Symptom Models Controlling for Income

- Definition lines: 1684-1785
- Output: Sensitivity Analysis: Association of Stress with Symptoms in Tobacco Exposed with and without COPD groups (lines 1679-1866)
- Cohorts: `COPD_data` and `Smokers_data`
- Shared covariates in all four models: `PSS + AGESSP + GENDER + prior_exac_category + DEM4`
- Outcomes:
  `COPDSCORE_SSP` via linear regression
  `ifelse(COPDSCORE_SSP >= 10, 1, 0)` via logistic regression
  `SGR_TOTALSCORE_V5_A` via linear regression
  `ifelse(MRC1_V5 >= 2, 1, 0)` via logistic regression
- Used for:
  Symptom sensitivity-analysis table only

## 4. Mediation / SEM Models

### 4A. Main Mediation Models with Continuous PSS

- Definition lines: 724-775
- Helper function: `run_sem_extract()`
- Cohort input: `COPD_stand_data`
- Core SEM structure:
  Mediator model: `{mediator_var} ~ PSS + AGESSP + GENDER + prior_exac_category`
  Outcome model: `{outcome_var} ~ PSS + mediator + AGESSP + GENDER + prior_exac_category`
- Effects extracted:
  indirect effect (`ind1` / ACME), direct effect (`ade`), total effect, proportion mediated
- Outcomes passed into the helper:
  `Y_HCUDRUG` = total exacerbations (binary)
  `COPDSCORE_SSP` = CAT score
  `SGR_TOTALSCORE_V5_A` = SGRQ score
- Used for:
  Table 3, mediator = `CURRENT_SMOKER_V5` / Smoking (lines 777-823)
  Table 4, mediator = `BOTH_PCT_BELOW_EQUAL_856` / Air Trapping (lines 825-873)

### 4B. Sensitivity-Analysis Mediation Models with Binary Stress

- Definition lines: 1889-1940
- Helper function: `run_sem_extract()`
- Cohort input: `COPD_stand_data`
- Core SEM structure:
  Mediator model: `{mediator_var} ~ PSS_group + AGESSP + GENDER + prior_exac_category`
  Outcome model: `{outcome_var} ~ PSS_group + mediator + AGESSP + GENDER + prior_exac_category`
- Effects extracted:
  indirect effect (`ind1` / ACME), direct effect (`ade`), total effect, proportion mediated
- Outcomes passed into the helper:
  `Y_HCUDRUG` = total exacerbations (binary)
  `COPDSCORE_SSP` = CAT score
  `SGR_TOTALSCORE_V5_A` = SGRQ score
- Used for:
  Sensitivity Analysis mediation table with Smoking mediator (lines 1869-1988)
  Sensitivity Analysis mediation table with Air Trapping mediator (lines 1990-2038)

## 5. Binary-PSS Sensitivity Analysis for Exacerbation Models

### 5A. Binary-PSS Logistic Models

- Definition lines: 2042-2055
- Output: Sensitivity Analysis: Association between perceived stress (binary) and total exacerbations in the following 12 months in Tobacco Exposed with COPD (lines 2040-2130)
- Object: `COPD_HCUDRUG_logit_models`
- Cohort: `COPD_data`
- Outcome: `ifelse(PEX_HCUDRUG_1_YEAR_AFT > 0, 1, 0)`
- Models/covariates:
  - `unadjusted_model1`: `PSS_group`
  - `unadjusted_model2`: `AGESSP`
  - `unadjusted_model3`: `GENDER`
  - `adjusted_model2`: `PSS_group + AGESSP + GENDER + prior_exac_category + NUM_DAYS_AFTER`
  - `adjusted_model3`: `PSS_group + AGESSP + GENDER + prior_exac_category + NUM_DAYS_AFTER + DEM4`
- Used for:
  Binary-PSS logistic sensitivity-analysis table only

### 5B. Binary-PSS Negative Binomial Models

- Definition lines: 2136-2147
- Output: Sensitivity Analysis: Association between perceived stress (binary) and total exacerbations in the following 12 months in Tobacco Exposed with COPD (Negative Binomial Regression) (lines 2134-2223)
- Object: `COPD_HCUDRUG_NB_models`
- Cohort: `COPD_data`
- Outcome: `PEX_HCUDRUG_1_YEAR_AFT`
- Offset: `offset(log(NUM_DAYS_AFTER))`
- Models/covariates:
  - `unadjusted_model1`: `PSS_group + offset(log(NUM_DAYS_AFTER))`
  - `unadjusted_model2`: `AGESSP + offset(log(NUM_DAYS_AFTER))`
  - `unadjusted_model3`: `GENDER + offset(log(NUM_DAYS_AFTER))`
  - `adjusted_model2`: `PSS_group + AGESSP + GENDER + prior_exac_category + offset(log(NUM_DAYS_AFTER))`
  - `adjusted_model3`: `PSS_group + AGESSP + GENDER + prior_exac_category + DEM4 + offset(log(NUM_DAYS_AFTER))`
- Used for:
  Binary-PSS negative binomial sensitivity-analysis table only

## 6. Commented-Out Model Definitions Not Used in Current Outputs

- Commented-out logistic models for `PEX_TOT_1_YEAR_AFT` appear at lines 200-213 and 246-254.
- Commented-out negative binomial models for `PEX_TOT_1_YEAR_AFT` appear at lines 357-368 and 396-403.
- These appear to be earlier versions for total exacerbations across all severities, but the active code currently uses:
  `PEX_HCUDRUG_1_YEAR_AFT` for treated exacerbations
  `PEX_SEVERE_1_YEAR_AFT` for severe exacerbations

## Quick Crosswalk by Output

- Figure 4: COPD logistic models, treated and severe exacerbation outcomes, Model 1 and Model 2 only.
- Figure 5: COPD negative binomial models, treated and severe exacerbation count outcomes, Model 1 and Model 2 only.
- Table 2: symptom models in COPD and smokers, adjusted for age, sex, and prior exacerbation history.
- Table 3: mediation through Smoking, using continuous PSS.
- Table 4: mediation through Air Trapping, using continuous PSS.
- Supplemental Table 2a: unadjusted logistic exacerbation models in COPD and smokers.
- Supplemental Table 2b: unadjusted negative binomial exacerbation models in COPD and smokers.
- Supplemental Table 3: full COPD treated-exacerbation logistic model set.
- Logistic severe-exacerbation table after Supplemental Table 3: full COPD severe logistic model set.
- Supplemental Table 5: full COPD treated-exacerbation negative binomial model set.
- Negative binomial severe-exacerbation table after Supplemental Table 5: full COPD severe negative binomial model set.
- Appendix A: ZINB vs NB comparison for COPD treated exacerbation counts.
- Sensitivity-analysis symptom table: same symptom outcomes, additionally adjusted for income.
- Sensitivity-analysis mediation tables: same mediators/outcomes, but with `PSS_group` instead of continuous `PSS`.
- Sensitivity-analysis binary-PSS logistic and negative binomial tables: COPD treated exacerbation models with `PSS_group`.
