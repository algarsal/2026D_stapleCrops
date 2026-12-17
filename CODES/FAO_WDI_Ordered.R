E.1_yield_by_crop <- all_crops_WDI %>%
  select(Country, Year, Item, Yield..kg.ha., GDP_per_capita, Population, Life_expectancy, Secondary_education_LV)
E.1.2 <- E.1_yield_by_crop %>% pivot_longer(
  cols = c()
)


E.2_production_by_crop <- all_crops_WDI %>% 
  select(Country, Year, Item, Production..tonnes., GDP_per_capita, Population, Life_expectancy, Secondary_education_LV)

