# Models and Variables Used in `Spiromics-Exacerbation-Tables.Rmd`

This reference documents the active statistical models and analysis variables in `Spiromics-Exacerbation-Tables.Rmd`. Variable meanings are taken from `SSP Main Data Dictionary.xlsx` when available. Variables created inside the Rmd are identified as derived variables.

## Analysis populations and preprocessing

The Rmd reads `../SSPbuild.csv`, recodes the four analysis groups, treats income code `6` (declines to answer) as missing, and creates analysis subsets:

| Object | Definition | Used for |
|---|---|---|
| `COPD_smoker_data` | All four groups: low/high stress COPD and low/high stress tobacco-exposed participants without COPD | Figures 2 and 3 |
| `COPD_data` | `Low Stress COPD` or `High Stress COPD` | COPD regression and mediation models |
| `Smokers_data` | `Low Stress TEPS` or `High Stress TEPS` | Tobacco-exposed-without-COPD regression models |
| `COPD_stand_data` | COPD subset after standardizing selected continuous variables | Main mediation models |

## Derived variables

| Variable | How it is created in the Rmd | Meaning |
|---|---|---|
| `prior_exac_category` | `ifelse(PEX_HCUDRUG_1_YEAR_BEF >= 2 \| PEX_SEVERE_1_YEAR_BEF >= 1, 1, 0)` | Prior exacerbation history: `1` if the participant had at least two healthcare-utilization exacerbations or at least one severe exacerbation during the year before the SSP date; otherwise `0`. |
| `PSS_group` | `ifelse(PSS_group == "High Stress (PSS 14-40)", 1, 0)` | Binary perceived-stress group: `1` for high stress and `0` for the reference/low-stress group. |
| `Y_TOT` | Binary indicator from `PEX_TOT_1_YEAR_AFT` | Any exacerbation in the year after the SSP date. Created for mediation preparation but not used in the reported mediation calls. |
| `Y_HCUDRUG` | Binary indicator from `PEX_HCUDRUG_1_YEAR_AFT` | Any healthcare-utilization exacerbation treated with antibiotics or steroids in the following year. |
| `Y_SEVERE` | Binary indicator from `PEX_SEVERE_1_YEAR_AFT` | Any exacerbation requiring an emergency-department visit or hospitalization in the following year. Created for mediation preparation but not used in the reported mediation calls. |
| `Y_HOSP` | Binary indicator from `PEX_HOSP_1_YEAR_AFT` | Any hospitalization-requiring exacerbation in the following year. Created for mediation preparation but not used in the reported mediation calls. |
| `CAT_high`* | `ifelse(COPDSCORE_SSP >= 10, 1, 0)` inside the model formula | CAT score of at least 10, representing the binary CAT outcome used in logistic symptom models. |
| `MMRC_high`* | `ifelse(MRC1_V5 >= 2, 1, 0)` inside the model formula | MMRC score of at least 2, representing the binary MMRC outcome used in logistic symptom models. |

\* `CAT_high` and `MMRC_high` are descriptive labels in this document; the Rmd does not save them as named columns.

`NUM_DAYS_AFTER` is used as follow-up time in the Rmd. It is not listed in the supplied dictionary; in context, it is the number of observed follow-up days after the SSP date.

## Variable dictionary for the models

### Primary exposure, demographic covariates, and prior history

| Variable | Meaning in the supplied data dictionary or Rmd | Role in models |
|---|---|---|
| `PSS` | PSS total score, range 0–40. The dictionary states that it is calculated from SSP9–SSP18, with reverse coding for the positively worded items. | Primary continuous perceived-stress exposure. |
| `PSS_group` | Derived binary version of stress group; see above. | Primary binary exposure in sensitivity analyses. |
| `AGESSP` | Age at the time of SSP. | Age covariate. |
| `GENDER` | Gender; dictionary coding is `1 = Male`, `2 = Female`. | Gender covariate. |
| `DEM4` | Total yearly household income; codes `1` through `5` range from under USD 15,000 to USD 75,000 or more, and `6` means decline to answer. The Rmd recodes `6` to missing. | Income covariate in sensitivity models. |
| `prior_exac_category` | Derived from `PEX_HCUDRUG_1_YEAR_BEF` and `PEX_SEVERE_1_YEAR_BEF`. | Prior exacerbation-history covariate in adjusted models. |
| `NUM_DAYS_AFTER` | Follow-up days after the SSP date; not defined in the supplied dictionary. | Adjustment covariate in logistic models and log-time offset in count models. |

### Exacerbation outcomes and history variables

| Variable | Meaning from the data dictionary | Role in models |
|---|---|---|
| `PEX_TOT_1_YEAR_AFT` | Total count of exacerbations one year after the SSP date. | Commented-out total-exacerbation models and mediation preparation. |
| `PEX_HCUDRUG_1_YEAR_AFT` | Total number of healthcare-utilization exacerbations treated with antibiotics or steroids one year after the SSP date; includes physician office, ED, or hospital treatment. | Primary treated-exacerbation outcome for logistic and negative-binomial models. |
| `PEX_SEVERE_1_YEAR_AFT` | Total number of exacerbations requiring an ED visit or hospitalization one year after the SSP date. | Primary severe-exacerbation outcome for logistic and negative-binomial models. |
| `PEX_HOSP_1_YEAR_AFT` | Total number of exacerbations requiring hospitalization one year after the SSP date. | Mediation preparation only. |
| `PEX_TOT_1_YEAR_BEF` | Total count of exacerbations one year before the SSP date. | Present in commented-out model versions. |
| `PEX_HCUDRUG_1_YEAR_BEF` | Number of healthcare-utilization exacerbations treated with antibiotics or steroids one year before the SSP date. | Input to `prior_exac_category`; also present in commented-out models. |
| `PEX_SEVERE_1_YEAR_BEF` | Number of exacerbations requiring ED visit or hospitalization one year before the SSP date. | Input to `prior_exac_category`. |
| `PEX_HOSP_1_YEAR_BEF` | Number of exacerbations requiring hospitalization one year before the SSP date. | Dictionary variable; not used in an active fitted model. |

### Symptom and mediation variables

| Variable | Meaning from the data dictionary | Role in models |
|---|---|---|
| `COPDSCORE_SSP` | CAT total score, range 0–40; higher scores indicate more symptoms and scores above 10 indicate high symptom burden. | Continuous linear outcome and binary CAT-at-least-10 logistic outcome. |
| `SGR_TOTALSCORE_V5_A` | St. George's Respiratory Questionnaire total score, range 0–100. | Continuous linear outcome and mediation outcome. |
| `MRC1_V5` | Modified Medical Research Council dyspnea score, range 0–4. | Binary MMRC-at-least-2 logistic outcome. |
| `CURRENT_SMOKER_V5` | Current smoking at Visit 5; dictionary coding is `0 = No`, `1 = Yes`. | Smoking mediator in mediation models. |
| `BOTH_PCT_BELOW_EQUAL_856` | Percentage of voxels in both lungs at or below `-856` Hounsfield units. | Air-trapping mediator. |
| `Smoking_Pack_Years_V5` | Smoking pack-years at Visit 5. | Standardized during mediation data preparation; not used as a mediator in the reported calls. |

## Model inventory

### 1. Logistic regression for future exacerbation occurrence

The binary outcome is whether the relevant count is greater than zero. The model family is `binomial(link = "logit")`; reported exponentiated coefficients are odds ratios.

For outcome $Y_i$, the general form is

$$
\operatorname{logit}\{\Pr(Y_i = 1)\} = \beta_0 + \beta_1X_{i1} + \cdots + \beta_pX_{ip}.
$$

#### COPD cohort

Objects: `COPD_HCUDRUG_logit_models` and `COPD_SEVERE_logit_models`; data: `COPD_data`.

| Model name | Outcome | Predictors |
|---|---|---|
| `unadjusted_model1` | Any `PEX_HCUDRUG_1_YEAR_AFT` or `PEX_SEVERE_1_YEAR_AFT` | `PSS` |
| `unadjusted_model2` | Same outcome | `AGESSP` |
| `unadjusted_model3` | Same outcome | `GENDER` |
| `adjusted_model2` | Same outcome | `PSS + AGESSP + GENDER + prior_exac_category + NUM_DAYS_AFTER` |
| `adjusted_model3` | Same outcome | `PSS + AGESSP + GENDER + prior_exac_category + NUM_DAYS_AFTER + DEM4` |

`adjusted_model2` is the adjusted model displayed in Figure 4. The unadjusted model and adjusted model are also used in the supplemental tables as specified by the Rmd.

#### Tobacco-exposed participants without COPD

Objects: `Smokers_HCUDRUG_logit_models` and `Smokers_SEVERE_logit_models`; data: `Smokers_data`.

| Model name | Outcome | Predictors |
|---|---|---|
| `unadjusted_model1` | Any treated or severe exacerbation, respectively | `PSS` |
| `adjusted_model` | Same outcome | `PSS + AGESSP + GENDER + prior_exac_category + NUM_DAYS_AFTER` |

#### Binary-PSS sensitivity analysis

The COPD treated-exacerbation logistic model is refit with `PSS_group` replacing `PSS`. The remaining model set is the same as the COPD model set, including `adjusted_model2` and `adjusted_model3`.

### 2. Negative-binomial regression for exacerbation counts

The count outcome is modeled with `MASS::glm.nb`. Follow-up time is included as an offset:

$$
\log\{\mathbb{E}(Y_i)\} = \beta_0 + \beta_1X_{i1} + \cdots + \beta_pX_{ip} + \log(\text{NUM\_DAYS\_AFTER}_i).
$$

The offset is `offset(log(NUM_DAYS_AFTER))`. Exponentiated coefficients are incidence-rate ratios, conditional on the follow-up-time adjustment.

#### COPD cohort

Objects: `COPD_HCUDRUG_NB_models` and `COPD_SEVERE_NB_models`; data: `COPD_data`.

| Model name | Outcome | Predictors plus offset |
|---|---|---|
| `unadjusted_model1` | Treated or severe exacerbation count, respectively | `PSS + offset(log(NUM_DAYS_AFTER))` |
| `unadjusted_model2` | Same outcome | `AGESSP + offset(log(NUM_DAYS_AFTER))` |
| `unadjusted_model3` | Same outcome | `GENDER + offset(log(NUM_DAYS_AFTER))` |
| `adjusted_model2` | Same outcome | `PSS + AGESSP + GENDER + prior_exac_category + offset(log(NUM_DAYS_AFTER))` |
| `adjusted_model3` | Same outcome | `PSS + AGESSP + GENDER + prior_exac_category + DEM4 + offset(log(NUM_DAYS_AFTER))` |

`adjusted_model2` is the adjusted model displayed in Figure 5.

#### Tobacco-exposed participants without COPD

Objects: `Smokers_HCUDRUG_NB_models` and `Smokers_SEVERE_NB_models`; data: `Smokers_data`.

| Model name | Outcome | Predictors plus offset |
|---|---|---|
| `unadjusted_model1` | Treated or severe exacerbation count, respectively | `PSS + offset(log(NUM_DAYS_AFTER))` |
| `adjusted_model` | Same outcome | `PSS + AGESSP + GENDER + prior_exac_category + offset(log(NUM_DAYS_AFTER))` |

The binary-PSS sensitivity analysis uses the same COPD treated-exacerbation negative-binomial model set with `PSS_group` replacing `PSS`.

### 3. Symptom regression models

For both `COPD_data` and `Smokers_data`, the main symptom models use the same covariates: `PSS`, `AGESSP`, `GENDER`, and `prior_exac_category`.

| Model | R function | Outcome | Interpretation |
|---|---|---|---|
| 1 | `lm` | `COPDSCORE_SSP` | Mean change in CAT score per unit increase in PSS. |
| 2 | `glm`, binomial | `COPDSCORE_SSP >= 10` | Odds of high CAT symptom burden. |
| 3 | `lm` | `SGR_TOTALSCORE_V5_A` | Mean change in SGRQ score per unit increase in PSS. |
| 4 | `glm`, binomial | `MRC1_V5 >= 2` | Odds of MMRC score at least 2. |

The sensitivity symptom models add `DEM4` to every model. Results are reported in the symptom table and the income-adjusted sensitivity table.

### 4. Mediation / SEM models

The helper `run_sem_extract()` fits two linked regressions using `lavaan`:

$$
M_i = a_0 + a_1X_i + c_1\,\text{AGESSP}_i + c_2\,\text{GENDER}_i + c_3\,\text{prior\_exac\_category}_i + \varepsilon_{Mi},
$$

$$
Y_i = b_0 + c'X_i + b_1M_i + d_1\,\text{AGESSP}_i + d_2\,\text{GENDER}_i + d_3\,\text{prior\_exac\_category}_i + \varepsilon_{Yi}.
$$

The indirect effect is $a_1b_1$ (`ACME`), the direct effect is $c'$ (`ADE`), and the total effect is $c' + a_1b_1$. Continuous outcomes use `ML`; binary outcomes use ordered/WLSMV handling in the Rmd.

#### Main mediation models

- Exposure: continuous `PSS`.
- Covariates: `AGESSP`, `GENDER`, `prior_exac_category`.
- Mediators: `CURRENT_SMOKER_V5` (Smoking) and `BOTH_PCT_BELOW_EQUAL_856` (Air Trapping).
- Outcomes: `Y_HCUDRUG` (total treated exacerbation occurrence), `COPDSCORE_SSP` (CAT score), and `SGR_TOTALSCORE_V5_A` (SGRQ score).
- Analysis population: `COPD_stand_data`.

#### Binary-PSS mediation sensitivity models

The same mediator, covariate, and outcome structure is used, but `PSS_group` replaces continuous `PSS` as the exposure.

### 5. Zero-inflated negative-binomial comparison

The Rmd fits `COPD_HCUDRUG_ZINB_model` with `pscl::zeroinfl()` for treated exacerbation counts. The count component includes `PSS`, `AGESSP`, `GENDER`, `prior_exac_category`, and the follow-up-time offset. The zero-inflation component includes `PSS`, `AGESSP`, and `GENDER`. It is compared with `COPD_HCUDRUG_NB_models$adjusted_model2` using `vuong()`.

This is a model-comparison appendix, not one of the primary reported regression models.

## Non-model summaries in the Rmd

- Figure 2 summarizes `COPDSCORE_SSP`, `SGR_TOTALSCORE_V5_A`, and `MRC1_V5` by stress/COPD group.
- Figure 3 calculates annualized rates for `PEX_HCUDRUG_1_YEAR_AFT` and `PEX_SEVERE_1_YEAR_AFT` using `NUM_DAYS_AFTER`. It bootstraps participants 500,000 times and reports the mean and the 2.5th and 97.5th percentiles after conversion to events per 100 person-years.

## Variables present only in commented-out model code

The Rmd contains commented-out models using `PEX_TOT_1_YEAR_AFT` as the outcome, and earlier commented-out versions use `PEX_HCUDRUG_1_YEAR_BEF` or `PEX_TOT_1_YEAR_BEF` directly rather than `prior_exac_category`. These are retained in the source as historical alternatives and are not fitted by the active code.

## Source and scope notes

- The data-dictionary meanings above are transcribed from `SSP Main Data Dictionary.xlsx` in this repository.
- The Rmd sometimes uses friendly labels such as “total exacerbations” for the treated-exacerbation variable `PEX_HCUDRUG_1_YEAR_AFT`; this document preserves the exact variable name and dictionary definition.
- The Rmd creates `COPDSCORE_SSP` and `PSS` as derived variables in the supplied dictionary, so the dictionary's definitions should be used when interpreting their scores.
