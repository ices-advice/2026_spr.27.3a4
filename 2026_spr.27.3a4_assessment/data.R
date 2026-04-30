## Preprocess data, write TAF data tables

## Before:
## After:

library(icesTAF)
taf.library(smsR)

mkdir("data")

# set data directory
wd <- taf.data.path("sprat")


maxage <- 3
years = 1980:2025
nyear <- length(years)
seasons <- 1:2
nseason <- length(seasons)

dat <- getDataSMS(wd,
                  maxage = maxage,
                  survey.age = list(0:3, 1:3, 1:3), # Ages in the two surveys
                  survey.years = list(1982:2025, 1992:2025, 2006:2025),
                  survey.names = c('IBTS_Q1','IBTS_Q3', 'HERAS'),
                  survey.quarter = c(3,1, 1),
                  years = years,
                  seasons = seasons
                  
)

Qminage = c(0,1,1) 
Qmaxage = c(3,3,3) 
surveyStart = c(0,0.17,0) 
surveyEnd =  c(.5,.33,0.17) 
surveySeason = c(2,1,1) 


ages <- 0:maxage
beta <- 77157
Bpa <- 99842
Fcap <- 0.71 

Surveyobs <- survey_to_matrix(dat[['survey']], years)

Surveyobs[4,,3] <- -1 # Remove heras 3 group

Qminage = c(0,1,1) 
Qmaxage = c(3,3,2) 

surveyCV =  list(c(0,1,2),
                 c(1,2,3),
                 c(1)
) 

Catchobs <- df_to_matrix(dat[['canum']], season =  1:2)
#Catchobs[]

nocatch <- read.table(file.path(wd,'zero_catch_year_season.in'), comment = '#')#, skip = 3)

df.tmb <- get_TMB_parameters(
  mtrx = dat[['mtrx']], # List that contains M, mat, west, weca
  Surveyobs = Surveyobs, # Survey observations (dimensions age, year, quarter, number of surveys)
  Catchobs = Catchobs, # Catch observations  (dimensions age, year, quarter)
  years = years, # Years to run
  # endYear = 2022,
  leavesurveyout = c(1,1,1),
  nseason = nseason, # Number of seasons
  ages = ages, # Ages of the species
  recseason = 1, # Season where recruitment occurs
  CminageSeason = c(0,0),
  Fmaxage = 3, # Fully selected fishing mortality age
  Qminage = Qminage, # Qminage = c(0,1) minimum age in surveys
  Qmaxage = Qmaxage, #Qmaxage = c(1,3)
  minSDcatch = .2,
  maxSDcatch = 10,
  minSDsurvey = .3,
  # peneps = 1e-7,
  blocks = c(1980,2015),
  Fbarage = c(1,2),
  tuneCatch = 1,
  tuneStart = 2011,#2012, # Put this into the last selectivity season
  endFseason = 1, # which season does fishing stop in the final year of data
  nocatch = as.matrix(nocatch),
  surveyStart = surveyStart, #c(0.75,0)
  surveyEnd =  surveyEnd, # c(1,0) Does the survey last throughout the season it's conducted?
  surveySeason = surveySeason, # c(2,1)Which seasons do the surveys occur in
  surveySD =  surveyCV, #c(1,2)),
  catchSD = list(c(0,1,2),
                 c(0,1,2)),
  csd_break = c(2006),
  estSD = c(0,0,0), # Estimate
  beta = beta, # Hockey stick plateau
  nllfactor = c(1,1,1) # Factor for relative strength of log-likelihood
  
)


df.tmb$Bpa <- Bpa

saveRDS(df.tmb, file = "data/df.tmb.rds")
saveRDS(Bpa, file = "data/Bpa.rds")
