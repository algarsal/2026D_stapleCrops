library(tidyverse)

# 1. Load your saved dataset
FAO_WDI_ordered_data <- read.table("CSV_Files_FAO/FAO_WDI_ordered_data.csv", header = TRUE)

# 2. Select all 4 WDI indicators AND all 6 Crop Yields
# (Automatically grabs all columns ending in '_Yield' plus your 4 WDI columns)
pca_data_full <- FAO_WDI_ordered_data %>%
  select(
    Country, Year,
    GDP_per_capita, Population, Life_expectancy, Secondary_education_LV,
    ends_with("_Yield")
  ) %>%
  drop_na()

# Check how many rows/countries remain
print(paste("Rows used:", nrow(pca_data_full), "| Countries:", n_distinct(pca_data_full$Country)))

# 3. Run PCA across all WDI + Crop Yield variables together
pca_model <- pca_data_full %>%
  select(-Country, -Year) %>%
  prcomp(center = TRUE, scale. = TRUE)

# 4. Prepare country points and variable arrows
pca_scores <- bind_cols(pca_data_full %>% select(Country, Year), as_tibble(pca_model$x))

pca_arrows <- as_tibble(pca_model$rotation, rownames = "Variable") %>%
  mutate(
    Type = ifelse(grepl("_Yield$", Variable), "Crop Yield", "WDI Indicator"),
    PC1 = PC1 * 4.5,   # Scale arrows for clear visibility
    PC2 = PC2 * 4.5
  )

var_explained <- round(summary(pca_model)$importance[2, 1:2] * 100, 1)

# 5. Plot everything together (color-coding WDI arrows vs. Crop Yield arrows!)
ggplot() +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey75") +
  geom_vline(xintercept = 0, linetype = "dashed", color = "grey75") +
  # Country dots in the background
  geom_point(data = pca_scores, aes(x = PC1, y = PC2), color = "grey70", alpha = 0.5) +
  # Arrows colored by WDI vs. Crop Yield
  geom_segment(
    data = pca_arrows,
    aes(x = 0, y = 0, xend = PC1, yend = PC2, color = Type),
    arrow = arrow(length = unit(0.25, "cm")),
    linewidth = 1
  ) +
  geom_text(
    data = pca_arrows,
    aes(x = PC1 * 1.15, y = PC2 * 1.15, label = Variable, color = Type),
    size = 3.5,
    fontface = "bold",
    show.legend = FALSE
  ) +
  scale_color_manual(values = c("Crop Yield" = "#1b9e77", "WDI Indicator" = "#d95f02")) +
  labs(
    title = "PCA Biplot: How WDI Indicators & Crop Yields Relate to Each Other",
    subtitle = "Arrows pointing together are positively correlated; opposite arrows are negatively correlated",
    x = paste0("PC1 (", var_explained[1], "% variance)"),
    y = paste0("PC2 (", var_explained[2], "% variance)"),
    color = "Variable Group"
  ) +
  theme_minimal()


#create principle component plot for each year (all crops all WDI variables covered) for each year one such plot.

