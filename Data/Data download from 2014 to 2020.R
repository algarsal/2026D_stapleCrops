# Download rainfall and temperature for 17 Asian countries (2003, 2014-2020)
# Run from the project root folder

library(tidyverse)
library(jsonlite)

# ISO3 code = country name (same names as in your data)
countries <- c(
  ARM = "Armenia",    AZE = "Azerbaijan", BGD = "Bangladesh",   IND = "India",
  IDN = "Indonesia",  IRQ = "Iraq",       JPN = "Japan",        KAZ = "Kazakhstan",
  LBN = "Lebanon",    MYS = "Malaysia",   NPL = "Nepal",        PAK = "Pakistan",
  QAT = "Qatar",      SAU = "Saudi Arabia", LKA = "Sri Lanka",  TJK = "Tajikistan",
  THA = "Thailand"
)
years <- c(2003, 2014:2020)

# 1. Rainfall (mm per year) from the World Bank API
rain_url <- paste0(
  "https://api.worldbank.org/v2/country/", paste(names(countries), collapse = ";"),
  "/indicator/AG.LND.PRCP.MM?format=json&date=2003:2020&per_page=1000"
)
rain_raw <- fromJSON(rain_url)[[2]]
rain <- tibble(code = rain_raw$countryiso3code,
               Year = as.integer(rain_raw$date),
               average_rain_fall_mm_per_year = rain_raw$value)

# 2. Average annual temperature (deg C) from Our World in Data
temp_url <- paste0("https://ourworldindata.org/grapher/average-annual-surface-temperature.csv",
                   "?v=1&csvType=full&useColumnShortNames=false")
temp_raw <- read.csv(temp_url)
temp_col <- setdiff(names(select(temp_raw, where(is.numeric))), "Year")[1]
temp <- tibble(code = temp_raw$Code,
               Year = temp_raw$Year,
               avg_temp = temp_raw[[temp_col]])

# 3. Combine: one row per Country-Year
climate_asia <- expand_grid(code = names(countries), Year = years) |>
  mutate(Country = unname(countries[code])) |>
  left_join(rain, by = c("code", "Year")) |>
  left_join(temp, by = c("code", "Year")) |>
  select(Country, Year, average_rain_fall_mm_per_year, avg_temp) |>
  arrange(Country, Year)

# 4. Save in the project folder
dir.create("Data", showWarnings = FALSE)
write.csv(climate_asia, "Data/climate_asia_2003_2014-2020.csv", row.names = FALSE)

# 5. Check
print(dim(climate_asia))              # expected: 136 rows, 4 columns
print(colSums(is.na(climate_asia)))   # ideally all 0
print(head(climate_asia, 10))


****************
  # Download total pesticide use in tonnes (FAO data via Our World in Data)
  # 17 Asian countries, 2003 and 2014-2020. Run from the project root folder.
  
  library(tidyverse)

countries <- c(
  ARM = "Armenia",    AZE = "Azerbaijan", BGD = "Bangladesh",   IND = "India",
  IDN = "Indonesia",  IRQ = "Iraq",       JPN = "Japan",        KAZ = "Kazakhstan",
  LBN = "Lebanon",    MYS = "Malaysia",   NPL = "Nepal",        PAK = "Pakistan",
  QAT = "Qatar",      SAU = "Saudi Arabia", LKA = "Sri Lanka",  TJK = "Tajikistan",
  THA = "Thailand"
)
years <- c(2003, 2014:2020)

url <- paste0("https://ourworldindata.org/grapher/pesticide-use-tonnes.csv",
              "?v=1&csvType=full&useColumnShortNames=false")
raw <- read.csv(url)
value_col <- setdiff(names(select(raw, where(is.numeric))), "Year")[1]
pest <- tibble(code = raw$Code, Year = raw$Year, pesticides_tonnes = raw[[value_col]])

pesticides_asia <- expand_grid(code = names(countries), Year = years) |>
  mutate(Country = unname(countries[code])) |>
  left_join(pest, by = c("code", "Year")) |>
  select(Country, Year, pesticides_tonnes) |>
  arrange(Country, Year)

dir.create("Data", showWarnings = FALSE)
write.csv(pesticides_asia, "Data/pesticides_asia_2003_2014-2020.csv", row.names = FALSE)

print(dim(pesticides_asia))              # expected: 136 rows, 3 columns
print(colSums(is.na(pesticides_asia)))   # ideally all 0
print(head(pesticides_asia, 10))

##########################
library(dplyr)
path <- "Data/stable_crop_final_data_17-12-2026.Rdata"

# 1. purani file ka backup (dobara chalane par overwrite nahi hoga)
file.copy(path, "Data/stable_crop_final_data_17-12-2026_OLD.Rdata", overwrite = FALSE)

# 2. merged file load karo aur pesticides ek hi source se lo
load("Data/stable_crop_final_data_merged.Rdata")
src <- read.csv("https://ourworldindata.org/grapher/pesticide-use-tonnes.csv?v=1&csvType=full&useColumnShortNames=false")
new <- data.frame(Country = src$Entity, Year = src$Year, pesticides_tonnes = src$Pesticide.use)
stable_crop_final_data_17_12_2026 <- rows_update(stable_crop_final_data_17_12_2026, new,
                                                 by = c("Country","Year"), unmatched = "ignore")
analysis_data <- filter(stable_crop_final_data_17_12_2026,
                        average_rain_fall_mm_per_year > 0, avg_temp != 0)

# 3. usi naam se save
save(stable_crop_final_data_17_12_2026, analysis_data, crops_list, predictors, file = path)

# 4. check
load(path)
df <- stable_crop_final_data_17_12_2026
print(dim(df))                          # 519  27
print(colSums(df[predictors] == 0))     # sab 0
print(round(tapply(df$pesticides_tonnes, df$Country, max)))

#############

library(dplyr)
src <- read.csv("https://ourworldindata.org/grapher/pesticide-use-tonnes.csv?v=1&csvType=full&useColumnShortNames=false")
print(names(src))
col <- setdiff(names(src)[sapply(src, is.numeric)], "Year")[1]
new <- data.frame(Country = src$Entity, Year = src$Year, pesticides_tonnes = src[[col]])

print(anti_join(df, new, by = c("Country","Year"))[c("Country","Year")])  # jo match nahi hue
df <- rows_update(df, new, by = c("Country","Year"), unmatched = "ignore")

print(round(tapply(df$pesticides_tonnes, list(df$Country, df$Year >= 2014), mean)))



###############
library(dplyr); library(jsonlite)
path <- "Data/stable_crop_final_data_17-12-2026.Rdata"
file.copy(path, "Data/stable_crop_final_data_before_GDP.Rdata", overwrite = FALSE)
load(path)

iso <- c(Armenia="ARM", Azerbaijan="AZE", Bangladesh="BGD", India="IND", Indonesia="IDN", Iraq="IRQ",
         Japan="JPN", Kazakhstan="KAZ", Lebanon="LBN", Malaysia="MYS", Nepal="NPL", Pakistan="PAK",
         Qatar="QAT", `Saudi Arabia`="SAU", `Sri Lanka`="LKA", Tajikistan="TJK", Thailand="THA")
url <- paste0("https://api.worldbank.org/v2/country/", paste(iso, collapse = ";"),
              "/indicator/NY.GDP.PCAP.KD?format=json&date=1990:2020&per_page=1000")
w <- fromJSON(url)[[2]]
new <- data.frame(Country = names(iso)[match(w$countryiso3code, iso)],
                  Year = as.numeric(w$date), GDP_per_capita = w$value)

full <- rows_update(stable_crop_final_data_17_12_2026, new, by = c("Country","Year"), unmatched = "ignore")
print(full[full$Country == "Iraq" & full$Year <= 2005, c("Year","GDP_per_capita")])
miss <- full[is.na(full$GDP_per_capita), c("Country","Year")]
print(miss)

if (nrow(miss) == 0) {   # koi value missing ho to save nahi hoga
  stable_crop_final_data_17_12_2026 <- full
  analysis_data <- full
  save(stable_crop_final_data_17_12_2026, analysis_data, crops_list, predictors, file = path)
  cat("SAVED\n")
}



##################
library(dplyr)
load("Data/stable_crop_final_data_17-12-2026.Rdata")
df <- stable_crop_final_data_17_12_2026 |> arrange(Country, Year)

print(dim(df))
print(all.equal(df, arrange(analysis_data, Country, Year), check.attributes = FALSE))
cat("duplicates:", sum(duplicated(df[c("Country","Year")])), "| NA:", sum(is.na(df)), "\n")
print(sapply(df[predictors], function(v) signif(range(v), 4)))     # min, max
print(sapply(crops_list, function(cr) sum((df[[cr]] > 0) != (df[[paste0(cr, "_Production")]] > 0))))

# GDP mein ek saal mein 25% se zyada badlav
print(as.data.frame(df |> group_by(Country) |> mutate(chg = GDP_per_capita / lag(GDP_per_capita) - 1) |>
                      ungroup() |> filter(abs(chg) > 0.25) |> select(Country, Year, GDP_per_capita, chg)))

print(file.exists(c("Data/stable_crop_final_data_17-12-2026_OLD.Rdata",
                    "Data/stable_crop_final_data_before_GDP.Rdata")))





