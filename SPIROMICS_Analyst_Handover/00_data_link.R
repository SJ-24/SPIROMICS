# Shared data-access layer. See README.md for path precedence and validation.
# Source this file before calling load_ssp(); never modify the input CSV here.
# SPIROMICS data linkage v2 -- lowercase identifier compatibility
# if (!nzchar(Sys.getenv("SSP_DATA_DIR"))) {
#   Sys.setenv(SSP_DATA_DIR = "C:/Users/tna566/OneDrive - The University of Texas at Austin/Documents/Thomas Dell Med Projects/Parekh K23 Aim 1 SPIROMICS Data/Main Datasets")
# }
if (!nzchar(Sys.getenv("SSP_DATA_DIR"))) {
  Sys.setenv(SSP_DATA_DIR = "./")
}
load_ssp <- function() {
  message("SPIROMICS loader v2: identifier alias enabled")
  root <- Sys.getenv("SSP_DATA_DIR")
  if (!nzchar(root) || !dir.exists(root)) stop("Set SSP_DATA_DIR to your local Main Datasets folder")
  f <- file.path(root, "SSPbuild.csv")
  if (!file.exists(f)) stop("SSPbuild.csv not found; make the OneDrive file available offline")
  d <- read.csv(f, stringsAsFactors=FALSE)
  if (!"SUBJID" %in% names(d) && "subjid" %in% names(d)) {
    d$SUBJID <- d$subjid
    message("Identifier mapped: subjid -> SUBJID")
  }
  if (all(c("SUBJID", "subjid") %in% names(d)) && !identical(as.character(d$SUBJID), as.character(d$subjid))) stop("Identifier columns disagree")
  needed <- c("SUBJID","Group","PSS_group","PSS","AGESSP","GENDER","DEM4","NUM_DAYS_AFTER","COPDSCORE_SSP","SGR_TOTALSCORE_V5_A","MRC1_V5","CURRENT_SMOKER_V5","Smoking_Pack_Years_V5","BOTH_PCT_BELOW_EQUAL_856", paste0(rep(c("PEX_TOT","PEX_HCUDRUG","PEX_SEVERE","PEX_HOSP"),each=2),"_1_YEAR_",rep(c("BEF","AFT"),4)))
  absent <- setdiff(needed,names(d)); if(length(absent)) stop("Missing columns: ",paste(absent,collapse=", "))
  if(anyNA(d$SUBJID)||anyDuplicated(d$SUBJID)) stop("Missing or duplicate SUBJID; verify data grain")
  if(any(d$NUM_DAYS_AFTER<=0,na.rm=TRUE)) stop("Nonpositive follow-up time")
  if(any(!d$PSS %in% 0:40 & !is.na(d$PSS))) stop("Invalid PSS")
  if(any(!d$GENDER %in% c(1,2) & !is.na(d$GENDER))) stop("Unexpected gender codes")
  if(any(!d$DEM4 %in% 1:6 & !is.na(d$DEM4))) stop("Unexpected income codes")
  for(v in grep("^PEX_.*_1_YEAR_",needed,value=TRUE)) if(any(d[[v]]<0 | d[[v]]!=floor(d[[v]]),na.rm=TRUE)) stop("Invalid count: ",v)
  message("Validation passed: ", nrow(d), " rows; ", ncol(d), " columns")
  d
}
