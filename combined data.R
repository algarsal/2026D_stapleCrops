
#install.packages("tidyverse")
library(tidyverse)
library(writexl)
fao <- read.csv("Data/cleaned data staple crops/FAO cleaned data.csv", sep = " ")
kaggle <- read.csv("Data/cleaned data staple crops/kaggle cleaned data.csv", sep = " ")
glimpse(fao)
glimpse(kaggle)

colnames(kaggle)[colnames(kaggle) == "Area"] <- "Country"
fao2 <- fao[,1:6]

joindf <- left_join(kaggle, fao2, by = c("Country", "Year"))

save(joindf, file = "Data/combineddata.Rdata")
write.csv(joindf, file = "Data/combineddata.csv", row.names = FALSE)
write_excel_csv(joindf, file = "Data/combineddata.xl")
write_xlsx(joindf, path = "Data/combineddata.xlsx")
