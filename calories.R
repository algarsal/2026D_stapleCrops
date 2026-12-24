library(tidyverse)
library(knitr)
library(broom)
library(car)
library (dplyr)

load("Data/stable_crop_final_data_17-12-2026.Rdata")

crops_all  <- c("Maize", "Potatoes", "Wheat", "Rice, paddy", "Soybeans")
calories_crops_kcal100g <- c(372,81,346,386,421)

df_cal <- df_mlr_nolog

df_cal[14] <-   df_cal$Maize*calories_crops_kcal100g[1]
df_cal[15] <-   df_cal$Potatoes*calories_crops_kcal100g[2]
df_cal[16] <-   df_cal$Wheat*calories_crops_kcal100g[3]
df_cal[17] <-   df_cal$`Rice, paddy`*calories_crops_kcal100g[4]
df_cal[18] <-   df_cal$Soybeans*calories_crops_kcal100g[5]
df_cal[19] <- df_cal[14]+df_cal[15]+df_cal[16]+df_cal[17]+df_cal[18]


df_cal[20] <- df_cal[14]/df_cal[19]
df_cal[21] <- df_cal[15]/df_cal[19]
df_cal[22] <- df_cal[16]/df_cal[19]
df_cal[23] <- df_cal[17]/df_cal[19]
df_cal[24] <- df_cal[18]/df_cal[19]
