library(tidyverse)

load("Data/stable_crop_final_data_17-12-2026.Rdata")

# Wide to long: one row per Country-Year-Crop
plot_data <- stable_crop_final_data_17_12_2026 |>
  pivot_longer(all_of(crops_list), names_to = "Crop", values_to = "Yield")

# All years, including missing ones such as 2003
all_years <- seq(min(plot_data$Year), max(plot_data$Year))

dir.create("Plots", showWarnings = FALSE)

countries <- sort(unique(as.character(plot_data$Country)))

for (cn in countries) {
  p <- plot_data |>
    filter(Country == cn) |>
    ggplot(aes(x = factor(Year, levels = all_years), y = Yield, fill = Crop)) +
    geom_col(width = 0.7) +
    scale_x_discrete(drop = FALSE) +   # keep empty years on the axis
    scale_fill_viridis_d(name = "") +
    labs(title = paste("Crop yield:", cn), x = "Year", y = "Yield (hg/ha)") +
    theme_minimal() +
    theme(axis.text.x = element_text(angle = 90, vjust = 0.5))
  
  print(p)
  ggsave(paste0("Plots/yield_", cn, ".png"), p, width = 10, height = 6, bg = "white")
}

length(countries)   # number of graphs
