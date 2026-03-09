library(mice)
data <- read.csv("/corral-secure/utdmc/Biomedical-Data-Scie/ParekhSpiromics/SSPbuild.csv")

data$Group <- recode(data$Group,
                     "COPD Low Stress" = "Low Stress COPD",
                     "COPD High Stress" = "High Stress COPD",
                     "Smokers without COPD High Stress" = "High Stress Smoker",
                     "Smokers without COPD Low Stress" = "Low Stress Smoker")

### Remove invalid DEM4 category
data$DEM4[data$DEM4 == 6] <- NA

### Convert DEM4 to ordered factor (for ordinal imputation)
data$DEM4 <- factor(data$DEM4,
                    levels = c(1,2,3,4,5),
                    ordered = TRUE)
data$Race <- factor(data$Race)

data$outcome <- ifelse(data$PEX_HCUDRUG_1_YEAR_AFT > 0, 1, 0)


meth <- make.method(data)

meth[] <- ""

meth["DEM4"] <- "polr"
meth["Race"] <- "polyreg"
meth["PSS"] <- "pmm"
meth["AGESSP"] <- "pmm"
meth["NUM_DAYS_AFTER"] <- "pmm"
meth["PEX_HCUDRUG_1_YEAR_AFT"] <- "pmm"
meth["Smoking_Pack_Years_V5"] <- "pmm"

vars <- c("PSS",
          "AGESSP",
          "GENDER",
          "NUM_DAYS_AFTER",
          "Race",
          "Group",
          "PEX_HCUDRUG_1_YEAR_AFT",
          "Smoking_Pack_Years_V5",
          "DEM4")
colSums(is.na(data[, vars]))

pred <- make.predictorMatrix(data)

pred[,] <- 0

pred["DEM4", c("PSS","AGESSP","GENDER","NUM_DAYS_AFTER","Smoking_Pack_Years_V5","Group")] <- 1

pred["Race", c("PSS","AGESSP","GENDER","NUM_DAYS_AFTER","Smoking_Pack_Years_V5","Group")] <- 1

pred["Smoking_Pack_Years_V5", c("PSS","AGESSP","GENDER","NUM_DAYS_AFTER","Race","Group")] <- 1

pred["NUM_DAYS_AFTER", c("PSS","AGESSP","GENDER","Race","Group")] <- 1

pred["PEX_HCUDRUG_1_YEAR_AFT", c("PSS","AGESSP","GENDER","Race","Group")] <- 1


imp <- mice(data,
            m = 10,
            method = meth,
            predictorMatrix = pred,
            seed = 123)

imp_long <- complete(imp, "long", include = TRUE)

imp_long$DEM4_bin <- ifelse(imp_long$DEM4 %in% c("1","2","3"), 0,
                            ifelse(imp_long$DEM4 %in% c("4","5"), 1, NA))

imp_long$DEM4_bin <- factor(imp_long$DEM4_bin)

imp <- as.mids(imp_long)

fit <- with(imp,
            glm(outcome ~ PSS +
                  AGESSP +
                  GENDER +
                  NUM_DAYS_AFTER +
                  DEM4_bin,
                family = binomial,
                subset = Group %in% c("Low Stress COPD",
                                      "High Stress COPD")))


pooled <- pool(fit)
summary(pooled)
