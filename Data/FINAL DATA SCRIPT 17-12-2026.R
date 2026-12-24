library(tidyverse)

fao    <- read.csv("Data/cleaned_data_staple_crops/FAO_WDI_ordered_data.csv", sep = " ")
kaggle <- read.csv("Data/cleaned_data_staple_crops/kaggle_cleaned_data.csv", sep = " ")

predictors <- c("average_rain_fall_mm_per_year", "pesticides_tonnes", "avg_temp",
                "GDP_per_capita", "Population", "Life_expectancy")
kcal <- c(Maize = 372, Potatoes = 81, Wheat = 346, Rice = 386,
          Soybeans = 421, Sugar_cane = 30)   # kcal per 100 g
crops_list <- names(kcal)

# Mean of repeated rows: one row per Country-Year
avg <- function(df) summarise(df, across(where(is.numeric), ~ mean(.x, na.rm = TRUE)),
                              .by = c(Country, Year))

kg <- kaggle |> rename(Country = Area) |> select(Country, Year, any_of(predictors)) |> avg()

fy <- fao |>
  select(-matches("second")) |>
  rename_with(~ .x |> str_replace(fixed("Maize_.corn."), "Maize") |>
                str_replace("Soya_beans", "Soybeans") |> str_remove("_Yield$")) |>
  avg()

# Combine, NA/NaN to 0, add calories per hectare (10 = yield in kg/ha, 1 = hg/ha)
stable_crop_final_data_17_12_2026 <- bind_rows(kg, fy) |>
  avg() |>
  mutate(across(where(is.numeric), ~ replace(.x, is.na(.x), 0)),
         across(all_of(crops_list), ~ .x * kcal[[cur_column()]] * 10, .names = "{.col}_kcal"),
         Total_kcal = rowSums(across(ends_with("_kcal")))) |>
  arrange(Country, Year)

# Rows with weather data, for PCA and regression
analysis_data <- filter(stable_crop_final_data_17_12_2026,
                        average_rain_fall_mm_per_year > 0, avg_temp != 0)

save(stable_crop_final_data_17_12_2026, analysis_data, crops_list, predictors,
     file = "Data/stable_crop_final_data_17-12-2026.Rdata")
write.csv(stable_crop_final_data_17_12_2026,
          "Data/stable_crop_final_data_17-12-2026.csv", row.names = FALSE)

dim(stable_crop_final_data_17_12_2026)   # expected: 519 rows, 27 columns
dim(analysis_data)                       # expected: 383 rows
