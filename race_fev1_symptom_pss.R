library(dplyr)
data <- read.csv("/corral-secure/utdmc/Biomedical-Data-Scie/ParekhSpiromics/SSPbuild.csv")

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




COPD_data %>%
  group_by(Race_3type) %>%
  summarise(
    n = n(),

    mean_CAT = mean(COPDSCORE_SSP, na.rm = TRUE),
    sd_CAT   = sd(COPDSCORE_SSP, na.rm = TRUE),

    prop_CAT10 = mean(COPDSCORE_SSP >= 10, na.rm = TRUE),

    mean_SGRQ = mean(SGR_TOTALSCORE_V5_A, na.rm = TRUE),
    sd_SGRQ   = sd(SGR_TOTALSCORE_V5_A, na.rm = TRUE),

    prop_MMRC2 = mean(MRC1_V5 >= 2, na.rm = TRUE),

    mean_PSS = mean(PSS, na.rm = TRUE),
    mean_age = mean(AGESSP, na.rm = TRUE),

    prop_female = mean(GENDER == 1, na.rm = TRUE)
  )

cor_test <- cor.test(
  COPD_data$PSS,
  COPD_data$FEV1PP_UT_GLI,
  use = "complete.obs"
)

cor_test
