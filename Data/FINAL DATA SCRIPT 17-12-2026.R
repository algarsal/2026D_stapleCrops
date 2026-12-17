library(tidyverse)
library(corrplot)   # for cor.mtest() later

# Project data folder
data_dir <- "~/2026D_stapleCrops/Data"

load(file.path(data_dir, "Maincombineddata.Rdata"))   # loads joindf

predictors <- c("average_rain_fall_mm_per_year", "pesticides_tonnes", "avg_temp",
                "GDP_per_capita", "Population", "Life_expectancy")
crops_all  <- c("Maize", "Potatoes", "Wheat", "Rice, paddy", "Soybeans")

df_mlr_nolog <- joindf |>
  filter(Item %in% crops_all, hg.ha_yield > 0) |>
  # Same predictor values for all rows of a Country-Year (mean)
  group_by(Country, Year) |>
  mutate(across(all_of(predictors), ~ mean(.x, na.rm = TRUE))) |>
  ungroup() |>
  # One row per Country-Year, one column per crop
  # Repeated yields are averaged, missing crops become 0
  pivot_wider(id_cols = c(Country, Year, all_of(predictors)),
              names_from = Item, values_from = hg.ha_yield,
              values_fn = mean, values_fill = 0) |>
  # Replace any remaining NA/NaN with 0
  mutate(across(where(is.numeric), ~ replace(.x, is.na(.x), 0))) |>
  arrange(Country, Year)

crops_list <- sort(intersect(names(df_mlr_nolog), crops_all))

# Save the cleaned data in the Data folder
save(df_mlr_nolog, crops_list, predictors,
     file = file.path(data_dir, "stable_crop_final_data_17-12-2026.Rdata"))
