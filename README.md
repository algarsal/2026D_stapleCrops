# 2026D_stapleCrops
Group: 

| Name                 | GitHub username                                 |
|----------------------|-------------------------------------------------|
| Jayant Rai           | [\@jayantrai12](https://github.com/jayantrai12) |
| Ekaterine Dugashvili | [\@ekaterine-dugashvili](https://github.com/ekaterine-dugashvili) |
| Ángel Costa Perales  | [\@Angelcosper](https://github.com/Angelcosper) |
| Anton Karl Philip    | [\@Jesus-Mari](https://github.com/Jesus-Mari)   |
| Mari Tchagiashvili    | [\@Maritchagi](https://github.com/Maritchagi)  |



## Methods

### 1. Data Sources

The data comes from two sources:

| Source | Variables used | File in repository | Link |
|--------|----------------|--------------------|------|
| **Kaggle** – Crop Yield Prediction Dataset | `Area` (country), `Item` (crop), `Year`, `hg/ha_yield`, `average_rain_fall_mm_per_year`, `pesticides_tonnes`, `avg_temp` | `kaggle_cleaned_data.csv` | https://www.kaggle.com/datasets/patelris/crop-yield-prediction-dataset/data?select=yield_df.csv |
| **FAO / WDI** | `GDP_per_capita`, `Population`, `Life_expectancy` | `FAO_WDI_ordered_data.csv` | https://data.apps.fao.org/catalog/dataset/crop-production-yield-harvested-area-and-processed-global-national-annual-faostat/resource/baad642c-1067-4a94-85ff-9a664fffba58 |

### 2. Structure of the Original Data

The original Kaggle file (`yield_df.csv`) has **28,242 observations** covering **1990 to 2013**. It contains the crop yield (hg/ha), average rainfall (mm/year), pesticide use (tonnes) and average temperature (°C) for each country, crop and year. The crops are Maize, Potatoes, Wheat, Rice (paddy) and Soybeans.

The FAO/WDI data adds three socio-economic variables for each country and year: GDP per capita, population and life expectancy.

### 3. Tools Used For data Cleaning 

- **R** and **RStudio**
- R packages: [list the packages you used, e.g. `dplyr`, `tidyr`]

### 4. Folder Structure

```
2026D_stapleCrops/
└── Data/
    └── cleaned_data_staple_crops/
        ├── kaggle_cleaned_data.csv
        ├── FAO_WDI_ordered_data.csv
        └── Maincombineddata.RData
```

### 5. Step-by-Step Procedure

**Step 1 – Download the data.**
Download `yield_df.csv` from the Kaggle link above. Download the GDP per capita, population and life expectancy data from FAO/WDI.

**Step 2 – Clean the Kaggle data.**
The `avg_temp` variable had **duplicate and multiple values for the same country and year** (for example, India had four different temperature readings). After discussing this with our teacher, we **took the mean** temperature for each country and year, so each country-year combination has one value. The cleaned result was saved as `kaggle_cleaned_data.csv`.

**Step 3 – Prepare the FAO/WDI data.**
The GDP per capita, life expectancy and population data were ordered by country and year and saved as `FAO_WDI_ordered_data.csv`.

**Step 4 – Load both files into R.**
Both cleaned files are stored in the `cleaned_data_staple_crops` folder and are read into R as data frames.

**Step 5 – Merge the two datasets.**
The Kaggle data and the FAO/WDI data were merged by **Country** and **Year** into one combined dataset. This dataset was saved as **`Maincombineddata.RData`**, which is the master dataset for all further analysis.

**Step 6 – Create the two analysis datasets from `Maincombineddata.RData`.**

1. **`joindf`** has one row per country, crop and year, with the columns `Country`, `Item`, `Year`, `hg.ha_yield`, `average_rain_fall_mm_per_year`, `pesticides_tonnes`, `avg_temp`, `GDP_per_capita`, `Population` and `Life_expectancy`. It is used for:
   - Correlation analysis between variables
   - Multivariate analysis

2. **`yield`** is a reshaped (wide-format) dataset with one row per country and year and one column per crop: `Country`, `Year`, `Maize`, `Potatoes`, `Wheat`, `Rice, paddy`, `Soybeans`. It is used for the **PCA (Principal Component Analysis)**.

**Step 7 – Run the analyses.**
- Correlation analysis using `joindf`
- Multivariate analysis using `joindf`
- PCA using `yield`

### 6. Reproducibility

To repeat this work:

1. Clone this repository.
2. Open the R project in RStudio.
3. Make sure `kaggle_cleaned_data.csv` and `FAO_WDI_ordered_data.csv` are in `Data/cleaned_data_staple_crops/`.
4. Install the required R packages.
5. Run the scripts in the order of Steps 4 to 7 to create `Maincombineddata.RData`, `joindf` and `yield`, and then run the analyses.
