#library(tidyverse)

#fao    <- read.csv("Data/cleaned_data_staple_crops/FAO_WDI_ordered_data.csv", sep = " ")
#kaggle <- read.csv("Data/cleaned_data_staple_crops/kaggle_cleaned_data.csv", sep = " ")

#predictors <- c("average_rain_fall_mm_per_year", "pesticides_tonnes", "avg_temp",
#                "GDP_per_capita", "Population", "Life_expectancy")
#kcal <- c(Maize = 372, Potatoes = 81, Wheat = 346, Rice = 386,
 #         Soybeans = 421, Sugar_cane = 30)   # kcal per 100 g
#crops_list <- names(kcal)

# Mean of repeated rows: one row per Country-Year
#avg <- function(df) summarise(df, across(where(is.numeric), ~ mean(.x, na.rm = TRUE)),
                #             .by = c(Country, Year))

#kg <- kaggle |> rename(Country = Area) |> select(Country, Year, any_of(predictors)) |> avg()

#fy <- fao |>
#  select(-matches("second")) |>
#  rename_with(~ .x |> str_replace(fixed("Maize_.corn."), "Maize") |>
#                str_replace("Soya_beans", "Soybeans") |> str_remove("_Yield$")) |>
#  avg()

# Combine, NA/NaN to 0, add calories per hectare (10 = yield in kg/ha, 1 = hg/ha)
#stable_crop_final_data_17_12_2026 <- bind_rows(kg, fy) |>
#  avg() |>
#  mutate(across(where(is.numeric), ~ replace(.x, is.na(.x), 0)),
#         across(all_of(crops_list), ~ .x * kcal[[cur_column()]] * 10, .names = "{.col}_kcal"),
#         Total_kcal = rowSums(across(ends_with("_kcal")))) |>
#  arrange(Country, Year)

# Rows with weather data, for PCA and regression
#analysis_data <- filter(stable_crop_final_data_17_12_2026,
#                        average_rain_fall_mm_per_year > 0, avg_temp != 0)

#save(stable_crop_final_data_17_12_2026, analysis_data, crops_list, predictors,
#     file = "Data/stable_crop_final_data_17-12-2026.Rdata")
#write.csv(stable_crop_final_data_17_12_2026,
#          "Data/stable_crop_final_data_17-12-2026.csv", row.names = FALSE)

#dim(stable_crop_final_data_17_12_2026)   # expected: 519 rows, 27 columns
#dim(analysis_data)                       # expected: 383 rows



##############################################this is to merge the 2014-2020
library(tidyverse)

fao     <- read.csv("Data/cleaned_data_staple_crops/FAO_WDI_ordered_data.csv", sep = " ")
kaggle  <- read.csv("Data/cleaned_data_staple_crops/kaggle_cleaned_data.csv", sep = " ")
climate <- read.csv("Data/climate_asia_2003_2014-2020.csv")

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

combined <- bind_rows(kg, fy) |> avg()

# NEW: fill only the MISSING rainfall/temperature; old values are not changed
print(anti_join(climate, combined, by = c("Country", "Year")))  # rows with no match
combined <- rows_patch(combined, climate, by = c("Country", "Year"),
                       unmatched = "ignore")

# Same for pesticides
pesticides <- read.csv("Data/pesticides_asia_2003_2014-2020.csv")
combined <- rows_patch(combined, pesticides, by = c("Country", "Year"),
                       unmatched = "ignore")

# Use ONE temperature source for ALL years (replaces the old Kaggle avg_temp)
src <- read.csv(paste0("https://ourworldindata.org/grapher/average-annual-surface-temperature.csv",
                       "?v=1&csvType=full&useColumnShortNames=false"))
src_col <- setdiff(names(select(src, where(is.numeric))), "Year")[1]
temp_all <- tibble(Country = src$Entity, Year = src$Year, avg_temp = src[[src_col]])
print(distinct(anti_join(combined, temp_all, by = c("Country", "Year")), Country))  # ideally empty
combined <- rows_update(combined, temp_all, by = c("Country", "Year"),
                        unmatched = "ignore")

# NA/NaN to 0, add calories per hectare (10 = yield in kg/ha, 1 = hg/ha)
stable_crop_final_data_17_12_2026 <- combined |>
  mutate(across(where(is.numeric), ~ replace(.x, is.na(.x), 0)),
         across(all_of(crops_list), ~ .x * kcal[[cur_column()]] * 10, .names = "{.col}_kcal"),
         Total_kcal = rowSums(across(ends_with("_kcal")))) |>
  arrange(Country, Year)

# Rows with weather data, for PCA and regression
analysis_data <- filter(stable_crop_final_data_17_12_2026,
                        average_rain_fall_mm_per_year > 0, avg_temp != 0)

save(stable_crop_final_data_17_12_2026, analysis_data, crops_list, predictors,
     file = "Data/stable_crop_final_data_merged.Rdata")
write.csv(stable_crop_final_data_17_12_2026,
          "Data/stable_crop_final_data_merged.csv", row.names = FALSE)

# ---- Checks ----
print(dim(stable_crop_final_data_17_12_2026))
print(dim(analysis_data))

# Missing predictors (stored as 0) in the newly added years
analysis_data |>
  filter(Year == 2003 | Year >= 2014) |>
  summarise(across(all_of(predictors), ~ sum(.x == 0))) |>
  print()

# Old (Kaggle) vs new (Our World in Data) temperature, same country and year
owid <- read.csv(paste0("https://ourworldindata.org/grapher/average-annual-surface-temperature.csv",
                        "?v=1&csvType=full&useColumnShortNames=false"))
temp_col <- setdiff(names(select(owid, where(is.numeric))), "Year")[1]
owid <- tibble(Country = owid$Entity, Year = owid$Year, new_temp = owid[[temp_col]])

inner_join(kg, owid, by = c("Country", "Year")) |>
  filter(Country %in% climate$Country) |>
  summarise(old = mean(avg_temp, na.rm = TRUE), new = mean(new_temp),
            difference = mean(new_temp - avg_temp, na.rm = TRUE), .by = Country) |>
  print()
