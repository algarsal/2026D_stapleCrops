library(tidyverse)
library(knitr)
library(broom)
library(car)
library (dplyr)
load("Data/stable_crop_final_data_17-12-2026.Rdata")

crops_all  <- c("Maize", "Potatoes", "Wheat", "Rice, paddy", "Soybeans")
calories_crops_kcal100g <- c(372,81,346,386,421)

df_mlr_nolog[14] <-   df_mlr_nolog$Maize*calories_crops_kcal100g[1]
df_mlr_nolog[15] <-   df_mlr_nolog$Potatoes*calories_crops_kcal100g[2]
df_mlr_nolog[16] <-   df_mlr_nolog$Wheat*calories_crops_kcal100g[3]
df_mlr_nolog[17] <-   df_mlr_nolog$`Rice, paddy`*calories_crops_kcal100g[4]
df_mlr_nolog[18] <-   df_mlr_nolog$Soybeans*calories_crops_kcal100g[5]
df_mlr_nolog[19] <- df_mlr_nolog[14]+df_mlr_nolog[15]+df_mlr_nolog[16]+df_mlr_nolog[17]+df_mlr_nolog[18]


df_mlr_nolog[20] <- df_mlr_nolog[14]/df_mlr_nolog[19]
df_mlr_nolog[21] <- df_mlr_nolog[15]/df_mlr_nolog[19]
df_mlr_nolog[22] <- df_mlr_nolog[16]/df_mlr_nolog[19]
df_mlr_nolog[23] <- df_mlr_nolog[17]/df_mlr_nolog[19]
df_mlr_nolog[24] <- df_mlr_nolog[18]/df_mlr_nolog[19]
