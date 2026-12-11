# SPIROMICS publication analysis — analyst handover

**10 December 2026 | Documentation of the existing publication workflow**

## 1. Purpose and files

This workflow estimates associations between perceived stress (PSS), respiratory symptoms, quality of life and subsequent exacerbations in the submitted tobacco-exposed SPIROMICS cohort. The main adjustment set is age, sex and prior frequent exacerbations. Additional analyses are distinguished from the main models. The code is not a prospective preregistration; results have already been examined.

| File | Role |
|---|---|
| `SPIROMICS_Publication.Rmd` | Annotated executable analysis; generates main and supplementary tables |
| `00_data_link.R` | Shared source-data loader and validation (from the prior OneDrive update) |
| `README.md` | This handover and reproducibility guide |
| `Email_to_Shijie.txt` | Draft correspondence |

The supplied `SPIROMICS_Publication.html` is a reference report, not an input to the analysis. No upstream manuscript CSV result files or other R Markdown reports are needed. The annotation adds comments only; no original executable lines were removed or changed. The loader included here comes from the previously supplied OneDrive update, whose publication Rmd matches the current uploaded Rmd line for line. The installed loader on the analyst's computer and the actual data file have not been independently inspected.

## 2. Exact input and data provenance

The only participant-level file read by this workflow is **`SSPbuild.csv`**, via `load_ssp()` in `00_data_link.R`. The default path in the included loader is:

```text
C:/Users/tna566/OneDrive - The University of Texas at Austin/Documents/Thomas Dell Med Projects/Parekh K23 Aim 1 SPIROMICS Data/Main Datasets/SSPbuild.csv
```

The directory is resolved in this order: nonempty Rmd `params$data_dir`, existing environment variable `SSP_DATA_DIR`, then the shared loader's default. The file name is fixed. There is no search for alternative files, no merge with another dataset, and no use of archived estimates as fitted inputs. The CSV is read using `read.csv(..., stringsAsFactors=FALSE)`; the source is not overwritten. A lowercase `subjid` is copied to `SUBJID` when necessary. If both exist, their character representations must agree. One row per nonmissing unique participant ID is required. The loader checks required columns, positive nonmissing follow-up, PSS range, sex and income codes, and nonnegative integer event counts. The Rmd checks HADS coding and submitted cohort counts.

The upstream creation date, derivation program, release/version and checksum of SSPbuild.csv are not established by the supplied code or report. Before handing off results, record those details with the data custodian. To verify the exact physical input on your machine:

```r
source("00_data_link.R")
f <- normalizePath(file.path(Sys.getenv("SSP_DATA_DIR"), "SSPbuild.csv"), mustWork=TRUE)
print(f)
print(file.info(f)[, c("size", "mtime")])
print(tools::md5sum(f))
d <- load_ssp()
print(dim(d))
```

Run this with the same directory override as the report. The checksum is a fingerprint, not a guarantee of clinical validity. Keep provenance records in the approved project storage. Do not attach participant-level data to ordinary email or this code package.

## 3. Reproduction instructions

Place the Rmd and loader in the same analysis directory. Open that directory in RStudio. Install packages once if needed:

```r
install.packages(c("rmarkdown", "knitr", "MASS", "flextable"))
```

RStudio/Pandoc is required for rendering. Ensure the authorized CSV is locally accessible (OneDrive: Always keep on this device, where permitted). In a clean R session, set the working directory to the folder containing the Rmd and loader. Run:

```r
data_dir <- "C:/Users/tna566/OneDrive - The University of Texas at Austin/Documents/Thomas Dell Med Projects/Parekh K23 Aim 1 SPIROMICS Data/Main Datasets"
stopifnot(file.exists(file.path(data_dir, "SSPbuild.csv")))
rmarkdown::render("SPIROMICS_Publication.Rmd",
  params=list(data_dir=data_dir, fev1_column="", ci_method="profile"),
  output_format="html_document")
```

Another analyst should replace `data_dir` with their authorized local directory. Use `output_format="word_document"` for Word. Each render re-estimates the models and creates a timestamped `publication_YYYYMMDD_HHMMSS` folder relative to the knitting directory (normally the Rmd folder). Keep outputs from one run together. The original report used folder `publication_20261210_103500`. Profile CIs are the default; `wald` is a distinct interval method, not a silent replacement. Leave FEV1 blank until the data dictionary confirms the correct numeric column. The code reports candidate names but does not choose one automatically.

## 4. Cohort construction

Selection is based on exact `Group` strings, not a new diagnosis algorithm using `COPD_Dx_UT` (the latter is checked for presence). The four labels must reconcile with PSS >=14 classification.

| Group label in source | Analysis population | Expected N |
|---|---|---:|
| COPD Low Stress | COPD | 194 |
| COPD High Stress | COPD | 117 |
| Smokers without COPD Low Stress | TEPS | 97 |
| Smokers without COPD High Stress | TEPS | 49 |
| Total | Pooled | 457 |

COPD N=311; TEPS N=146. Other labels are excluded. Pooled means these 457 participants, not a full 499-person classified cohort. No fixed sample size is imposed for regression beyond the cohort check; complete cases vary by outcome and model.

## 5. Variable map

| Analysis variable | Source / construction | Role |
|---|---|---|
| SUBJID | SUBJID or subjid alias | Identity and sample audit |
| PSS | PSS, 0–40 | Primary continuous exposure |
| HighPSS | PSS >=14 | Binary sensitivity / strata |
| Population | Group | Stratification |
| AGESSP | AGESSP | Age covariate |
| Sex | GENDER: 1 Male, 2 Female | Factor, male reference |
| Prior | PEX_HCUDRUG_1_YEAR_BEF >=2 OR PEX_SEVERE_1_YEAR_BEF >=1 | Main covariate |
| Income | DEM4 codes 1–5; 6 missing | Numeric sensitivity covariate |
| CAT / CAT10 | COPDSCORE_SSP / >=10 | Continuous / binary outcome |
| SGRQ | SGR_TOTALSCORE_V5_A | Continuous outcome |
| MMRC2 | MRC1_V5 >=2 | Binary outcome |
| Treated | PEX_HCUDRUG_1_YEAR_AFT | Count outcome; called Total (treated) |
| Severe | PEX_SEVERE_1_YEAR_AFT | Count outcome |
| NUM_DAYS_AFTER | NUM_DAYS_AFTER | Follow-up; divide by 365.25 for person-years |
| Dep / Anx | HDS_DEPRESSIONSCORE_V5 / HDS_ANXIETYSCORE_V5 | HADS sensitivity variables, 0–21 |
| Air | BOTH_PCT_BELOW_EQUAL_856 | Descriptive CT air trapping |
| Smoking | CURRENT_SMOKER_V5 | Descriptive current smoking; 0 noncurrent, 1 current |
| FEV1 | Analyst-verified `fev1_column` | Descriptive only; not mapped by default |

`All` (PEX_TOT_1_YEAR_AFT) and occurrence indicators for Treated, Severe and All are derived but not modeled in this report. `Income_factor` is unused. Pack-years, PSS_group, and other exacerbation columns are required by the shared loader but are not all predictors in this report. CAT is concurrent with PSS; the report describes SGRQ and mMRC as Visit 5 measures. Confirm clinical definitions and temporal ordering with the data dictionary.

## 6. Statistical methods

For participant i, let x_i=PSS, Z_i=(age, sex, prior frequent exacerbations), and t_i=follow-up days/365.25.

- Continuous CAT and SGRQ: linear model E(Y_i|x_i,Z_i)=alpha+beta*x_i+gamma'Z_i. Report beta, the mean score difference per PSS point.
- CAT >=10 and mMRC >=2: logistic model logit Pr(Y_i=1|x_i,Z_i)=alpha+beta*x_i+gamma'Z_i. Report exp(beta), the odds ratio per PSS point.
- Treated and severe count outcomes: negative binomial log-link model log E(Y_i|x_i,Z_i)=log(t_i)+alpha+beta*x_i+gamma'Z_i. Report exp(beta), incidence rate ratio per PSS point. The offset coefficient is fixed at 1; dispersion is estimated by MASS::glm.nb.

For the binary stress sensitivity, replace x_i by HighPSS; effects compare high vs low. All estimates are associations, not causal effects. Crude available models omit Z; matched crude models omit Z but use the adjusted sample. Main models include Z. Linear confidence intervals use t quantiles; default nonlinear intervals use profiling, with normal Wald intervals available by parameter. Coefficient-test p-values are nominal; no multiplicity correction is implemented. Profile intervals and Wald p-values can disagree near thresholds. Missing data are handled using complete cases, not imputation. The descriptive burden uses event/time-complete rows independently of regression covariates.

## 7. Table and output map

| Output CSV stem | Content |
|---|---|
| Table1 | Descriptive statistics by four groups and overall |
| Table2 | Treated/severe event burden, crude and main IRRs, COPD/TEPS |
| Table3 | CAT, CAT >=10, SGRQ, mMRC >=2; crude and main effects |
| TableS1 | COPD treated counts: main, income-restricted, income-adjusted; continuous/binary PSS |
| TableS2 | Same income sequence for respiratory symptom outcomes, by population |
| TableS3 | Pooled SGRQ, CAT, mMRC >=2 and treated counts; separate additional HADS or income adjustments; variable samples |
| TableS4 | Pooled residualized PSS for SGRQ, CAT and mMRC >=2, common HADS sample per outcome |
| TableS5 | Six outcomes in all three populations; main and additional HADS covariates on common samples |
| TableS6 | Crude available, crude matched and main adjusted results |
| S7_sample_checks | Selected paired-model participant ID equality checks |
| S7_fit_warnings | Warning/error records, if present |
| S7_reconciliation | Archived benchmark N/estimate comparisons |
| all_unrounded_estimates | Full precision estimates, intervals, p-values, N, status, model/exposure/population/outcome |
| sessionInfo.txt | R and package versions |

Main tables use crude available rather than matched crude; consult S6 when comparing adjustment effects. S1/S2 separate sample restriction from income adjustment. S4 fits PSS on depression, anxiety, or both and then uses the residual as exposure in the outcome model; CIs condition on estimated residuals. S5 instead adjusts raw PSS jointly or separately for HADS. Pooled models do not include COPD status in this version. S3 is not a same-sample comparison. Residualization is not mediation. No full-cohort, interaction, mediation, nonlinear spline or imputation/MNAR analysis is implemented here.

## 8. Quality checks and review of the supplied HTML

The shared model engine checks model convergence, outcome variation, finite coefficients/intervals and selected separation/dispersion warnings. Errors are captured as NE; finite warning-marked estimates carry an asterisk. The recorded membership checks compare sorted participant IDs in memory; selected pairs are checked, and absent reference keys are skipped. No IDs are exported by the Rmd. On failed fits the reported N is the attempted complete-case sample, not proof of a successful fit. This is not a comprehensive residual or influence diagnostic suite.

The supplied HTML reports all displayed selected ID checks as true. All 12 archived sample-size targets match; 11 rounded estimates match, and the TEPS severe crude estimate is not estimable. Examples: COPD treated crude IRR 1.07 (1.02, 1.12), N=294; adjusted IRR 1.04 (1.00, 1.09), N=272. Matched crude N=272. TEPS severe crude N=129 is NE; the main adjusted N=121 estimate is 1.03 (0.80, 1.27) with warnings. These are existing report values, not independently rerun results.

Before submission:

1. Confirm the data release/checksum, source derivation, cohort definitions and FEV1 column. Table 1 currently leaves FEV1 unmapped by default.
2. Reconcile descriptive prior-event thresholds (>2 treated and >1 severe) with model Prior (>=2 treated or >=1 severe). Do not silently change them.
3. Review sparse TEPS negative-binomial fits and profiling failures, including HADS-complete count models; diagnose causes before deciding on any alternative model. NE is not evidence of no association.
4. Confirm the main adjustment set against the agreed post-review plan and distinguish it from original age/sex-only models where applicable. Do not select covariates by p-values.
5. Review whether pooled analyses require COPD adjustment, and whether complete-case assumptions and HADS visit availability are defensible. Any changes require explicit documentation and rerunning affected tables.
6. Confirm manuscript numbering, rounding and interpretation against full precision outputs; review clinical coding and all warnings before submission.

## 9. Documentation validation

The annotated Rmd preserves all original lines in their original order; only R comments were added. The shared loader is included with two introductory comments. The actual participant-level CSV was not supplied, so no new statistical execution, result verification or source-file checksum was possible here. The reference HTML was inspected for the audit findings above. This is a documentation handover, not a certification that all estimates are publication-ready.
