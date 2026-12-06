
#install.packages("tidyverse")
library(tidyverse)
library(writexl)

dir()
fao <- read.csv("Data/cleaned_data_staple_crops/FAO_WDI_ordered_data.csv", sep = " ")
kaggle <- read.csv("Data/cleaned_data_staple_crops/kaggle_cleaned_data.csv", sep = " ")
glimpse(fao)
glimpse(kaggle)

colnames(kaggle)[colnames(kaggle) == "Area"] <- "Country"
fao2 <- fao[,1:5]

joindf <- left_join(kaggle, fao2, by = c("Country", "Year"))

save(joindf, file = "Data/combineddata.Rdata")
write.csv(joindf, file = "Data/combineddata.csv", row.names = FALSE)
write_xlsx(joindf, path = "Data/combineddata.xlsx")

