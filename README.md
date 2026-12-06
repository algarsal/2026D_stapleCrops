# 2026D_stapleCrops

title: "Predicting Staple Crop Yields in Asia under Climate Variability: Reproducing and Extending a Regression and Machine Learning Analysis in R"

Group members: 

| Name                 | GitHub username                                 |
|----------------------|-------------------------------------------------|
| Jayant Rai           | [\@jayantrai12](https://github.com/jayantrai12) |
| Ekaterine Dugashvili | [\@ekaterine-dugashvili](https://github.com/ekaterine-dugashvili) |
| Ángel Costa Perales  | [\@Angelcosper](https://github.com/Angelcosper) |
| Anton Karl Philip    | [\@Jesus-Mari](https://github.com/Jesus-Mari)   |
| Mari Tchagiashvili    | [\@Maritchagi](https://github.com/Maritchagi)  |

# Introduction. Why your project is interesting? and What is known already about it?  
Our project aims on predicting staple crop yields in Asian countries considering climate variability, since Asia's crop production is notably high and climate change in general is a problematic topic for many reasons. Especially we chose to focus on Asian countries to see how developing countries are affected by given subject and consider the time factor as one of the variables as well. 
Until this point it's known that machine learning and coupled climate-crop models can capture complex, non-linear yield swings driven mainly by temperature and rainfall shifts, though forecast skill varies by season, region, and lead time.

Citations include:

1) D. Hortizuela, Richard, and Thelma D. Palaoag. 2025. “Predicting Staple Crop Yields Under Climate Variability Using Multiple Regression Techniques.” Indonesian Journal of Electrical Engineering and Computer Science 40 (3): 1531. https://doi.org/10.11591/ijeecs.v40.i3.pp1531-1538;
2) PATEL, RISHI. n.d. “Crop Yield Prediction Dataset.” Www.Kaggle.Com. Accessed December 6, 2026. https://www.kaggle.com/datasets/patelris/crop-yield-prediction-dataset;
3) "FAO catalog." n.d. “Crop Production, Yield, Harvested Area and Processed (Crops - Crop Production, Yield and Harvested Area) - FAOSTAT - Crop Production, Yield, Harvested Area and Processed.” Fao.Org. Accessed December 6, 2026. https://data.apps.fao.org/catalog/dataset/crop-production-yield-harvested-area-and-processed-global-national-annual-faostat/resource/baad642c-1067-4a94-85ff-9a664fffba58;
4) Garmendia, Alfonso. 2025. “R for Life Sciences. Chapter 5: Hypothesis Testing.” Personales.Upv.Es. July 23, 2025. https://personales.upv.es/algarsal/R-tutorials/05_Tutorial-5_R-hypotheses-testing.html.
   
## Objectives and Hypotheses

Objectives for correlation analysis:
1) Describe the variables and normalise skewed ones;
2) Measure the direction and strength of each predictor–crop association;
3) Check how the predictors relate to each other, to decide which belong in the later multiple regression;
4) Compare whether the same predictors matter for all crops.

Objective of Linear models or Generalised Linear Models (GLMs): 
to test if changes in the independent variables (such as temperature, pesticide use...) within one country are associated with change in crop yield

Objective Analysis of changes and trends over time:
To describe and quantify how the yields of five staple crops (maize, potatoes, rice paddy, soybeans, wheat) changed between 1990 and 2013
in 17 Asian countries, and to compare these changes with trends in development indicators (GDP, life expectancy, population) and in
climate and input variables (temperature, rainfall, pesticide use). These analyses are descriptive: they show whether and how fast
variables changed, not why. A shared upward trend in yield and GDP does not show that one causes the other, because both could simply be
rising with time. Testing the relationship between yield and its predictors needs the multiple linear regression and correlation
analyses.

Objective of Data visualisation using maps:
represent the dataset using choropleth data visualization techniques.

### Aim

The aim of this study is to explore and model staple crop yields using multivariate and statistical methods. The project has two parts:

1. **PCA part:** use Principal Component Analysis (PCA) to explore patterns and relationships among crop yields across countries.
2. **Modelling part:** build and evaluate predictive models of staple crop yield in Asia.

### Part 1: Principal Component Analysis (PCA)

We want to:

- Identify which crops show similar patterns of variation across countries.
- Understand how much of the total variance is explained by each principal component.

We use the yields of five crops (**Maize, Potatoes, Wheat, Rice (paddy) and Soybeans**) from the Kaggle and FAO data (1990 to 2013).

### Part 2: Yield Prediction in Asia

Develop and evaluate predictive models of staple crop yield in Asia and perform an exploratory data analysis of crop yield and its relationship with:
- Rainfall
- Temperature
- Pesticide use
- GDP per capita
- Life expectancy
- Population

### Main Analyses

To reach these objectives we perform the following analyses:

- Correlation analysis between variables
- Multivariate analysis (including PCA)
- Linear models or Generalised Linear Models (GLMs)
- Analysis of changes and trends over time

### Hypotheses

*Correlation Hypotheses*. For every predictor–crop pair, H₀ is ρ = 0 (no monotonic association) and H₁ is ρ ≠ 0. Your expectations, with reasons:

GDP and life expectancy are positively associated with yield. Richer countries have better varieties, inputs and infrastructure.
Pesticide use is positively associated with yield. Crop protection reduces losses, which fits your plant protection subject.
Rainfall is positively associated with yield for rain-dependent crops (rice, maize, soybeans). There is no clear expectation for potatoes and wheat.
Temperature is probably weak or non-linear. Each crop has an optimum range.
Population has no biological expectation. Any association would be indirect.

**PCA**

- **H1:** Crop yields are correlated across countries, so a small number of principal components (for example, the first two) explain most of the total variance.
- **H2:** Crops with similar growing conditions (for example, Wheat and Potatoes) show similar patterns of variation and group together in the PCA.

**Yield and explanatory variables**

- **H3:** Rainfall, temperature and pesticide use have a significant effect on crop yield in Asia.
- **H4:** Socio-economic variables (GDP per capita, life expectancy and population) are associated with crop yield, with higher-income countries showing higher yields.
- **H5:** Crop yields have changed significantly over time (1990 to 2013), with a general increasing trend.

Hypotheses of Linear models or Generalised Linear Models (GLMs):
H₀: Changes in temperature, pesticide use, GDP per capita, population, and life expectancy within a country do not significantly explain crop yield changes once country differences and global time trends are controlled for.
H₁: Higher pesticide use and improvements in socioeconomic indicators (GDP per capita, life expectancy) are positively associated with crop yields within countries, whereas temperature changes affect yields differently depending on the crop.

Hypothesis for Analysis of changes and trends over time:
H₀: There is no linear change in crop yield over time (slope = 0) for any crop or country.
H₁: Crop yields changed over time (slope ≠ 0). We expect an increase, in line with the rising trends in the mean yield plot.

Hypotheses of Data visualisation using maps:
No hypotheses, just working and plotting the raw data. diffeences in production and other variables among other countries.

# Results. Figures and tables with captions and description of what do they mean. Never include citations in this part. This is only your work.

For the PCA analysis you can see -> 2026D_stapleCrops / Analysis / PCA.qmd;
For correlation analysis you can see ->  2026D_stapleCrops / Correlation analysis between variables.qmd;
For  Linear models or Generalised Linear Models (GLMs) -> 2026D_stapleCrops/MLR_Analysis.qmd;
For  Analysis of changes and trends over time -> 2026D_stapleCrops /changes_and _trends.qmd;
For multivariate analysys -> 2026D_stapleCrops / Multivariate analysis.qmd;
For Data visualisation using maps -> in progress. 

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
- R packages: [list the packages we used, e.g. `dplyr`, `tidyr`]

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
