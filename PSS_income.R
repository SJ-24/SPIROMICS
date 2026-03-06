library(dplyr)
data <- read.csv("SSPbuild.csv")

data$Group <- recode(data$Group,
                     "COPD Low Stress" = "Low Stress COPD",
                     "COPD High Stress" = "High Stress COPD",
                     "Smokers without COPD High Stress" = "High Stress Smoker",
                     "Smokers without COPD Low Stress" = "Low Stress Smoker")

# data$DEM4 <- factor(data$DEM4, levels = 1:6)
data$DEM4[data$DEM4 == 6] = NA

COPD_data <- subset(data, Group == "Low Stress COPD" |
                      Group == "High Stress COPD")
Smokers_data <- subset(data, Group == "Low Stress Smoker" |
                         Group == "High Stress Smoker")


cor(COPD_data$PSS, COPD_data$DEM4,
    method = "spearman",
    use = "complete.obs")



library(dplyr)

COPD_data %>%
  group_by(DEM4) %>%
  summarise(
    n = n(),
    mean_PSS = mean(PSS, na.rm = TRUE),
    sd_PSS = sd(PSS, na.rm = TRUE),
    median_PSS = median(PSS, na.rm = TRUE),
    IQR_PSS = IQR(PSS, na.rm = TRUE)
  )


COPD_data %>%
  group_by(GENDER) %>%
  summarise(
    n = n(),
    mean_PSS = mean(PSS, na.rm = TRUE),
    sd_PSS = sd(PSS, na.rm = TRUE),
    median_PSS = median(PSS, na.rm = TRUE),
    IQR_PSS = IQR(PSS, na.rm = TRUE)
  )

COPD_data$DEM4_merge <- with(COPD_data,
                             ifelse(DEM4 %in% c(1,2), 1,
                                    ifelse(DEM4 %in% c(3,4), 2,
                                           ifelse(is.na(DEM4), NA, 3)))
)

COPD_data$DEM4_2type <- with(COPD_data,
                             ifelse(DEM4 %in% c(1,2,3), 0,
                                    ifelse(DEM4 %in% c(4,5), 1, NA))
)

# COPD_data$DEM4_merge <- factor(COPD_data$DEM4_merge)


# Define model formulas (as actual formula objects, not strings)
formulas <- list(
  # unadjusted_model1 = as.formula(ifelse(PEX_TOT_1_YEAR_AFT > 0, 1, 0) ~ as.factor(DEM4)),
  continuous = as.formula(ifelse(PEX_TOT_1_YEAR_AFT > 0, 1, 0) ~ PSS + AGESSP + GENDER + NUM_DAYS_AFTER + DEM4),
  ordinal_2types = as.formula(ifelse(PEX_TOT_1_YEAR_AFT > 0, 1, 0) ~ PSS + AGESSP + GENDER + NUM_DAYS_AFTER + as.factor(DEM4_2type)),
  ordinal_3types = as.formula(ifelse(PEX_TOT_1_YEAR_AFT > 0, 1, 0) ~ PSS + AGESSP + GENDER + NUM_DAYS_AFTER + as.factor(DEM4_merge)),
  ordinal_5types = as.formula(ifelse(PEX_TOT_1_YEAR_AFT > 0, 1, 0) ~ PSS + AGESSP + GENDER + NUM_DAYS_AFTER + as.factor(DEM4))
  # adjusted_model3 = as.formula(ifelse(PEX_TOT_1_YEAR_AFT > 0, 1, 0) ~ PSS + AGESSP + GENDER + NUM_DAYS_AFTER + as.factor(DEM4) + PSS:DEM4)
)

# Fit models
COPD_TOT_logit_models <- lapply(formulas, function(f) glm(f, data = COPD_data, family = binomial(link = "logit")))


# summary(COPD_TOT_logit_models$unadjusted_model1)

# summary(COPD_TOT_logit_models$adjusted_model1)
#
# summary(COPD_TOT_logit_models$adjusted_model2)

# summary(COPD_TOT_logit_models$adjusted_model3)


sapply(COPD_TOT_logit_models, AIC)


COPD_data %>%
  group_by(DEM4) %>%
  summarise(rate = mean(PEX_TOT_1_YEAR_AFT > 0, na.rm = T),
            n = n())



formulas <- list(
  continuous = as.formula(ifelse(PEX_TOT_1_YEAR_AFT > 0, 1, 0) ~ PSS + AGESSP + GENDER + NUM_DAYS_AFTER + DEM4),
  ordinal_2types = as.formula(ifelse(PEX_TOT_1_YEAR_AFT > 0, 1, 0) ~ PSS + AGESSP + GENDER + NUM_DAYS_AFTER + as.factor(DEM4_2type)),
  ordinal_3types = as.formula(ifelse(PEX_TOT_1_YEAR_AFT > 0, 1, 0) ~ PSS + AGESSP + GENDER + NUM_DAYS_AFTER + as.factor(DEM4_merge)),
  ordinal_5types = as.formula(ifelse(PEX_TOT_1_YEAR_AFT > 0, 1, 0) ~ PSS + AGESSP + GENDER + NUM_DAYS_AFTER + as.factor(DEM4))
)

# Fit models
COPD_TOT_logit_models <- lapply(formulas, function(f) glm(f, data = COPD_data, family = binomial(link = "logit")))

sapply(COPD_TOT_logit_models, AIC)
