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
