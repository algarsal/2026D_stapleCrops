# Crop yield analysis: 6 staple crops, 17 countries, 1990-2020


######################################################################
# STEP 0: Look at the data (trend graphs and correlations)
######################################################################

library(ggplot2)
load("Data/stable_crop_final_data_17-12-2026.Rdata"); df <- analysis_data

# One page per variable, one small graph per country
vars <- c(crops_list, "pesticides_tonnes", "avg_temp",
          "GDP_per_capita", "Population", "Life_expectancy")

pdf("step0_trends.pdf", width = 14, height = 9)
for (v in vars) {
  d <- df
  d[[v]][d[[v]] == 0] <- NA          # 0 means crop not grown (or missing), so hide it
  print(ggplot(d, aes(Year, .data[[v]])) +
          geom_line() + geom_point(size = 0.6) +
          facet_wrap(~ Country, scales = "free_y") +
          labs(title = v))
}
dev.off()

# Correlation between predictors
print(round(cor(df[predictors]), 2))

######################################################################
# STEP 1: First model, wheat only
######################################################################

library(sandwich); library(lmtest); library(car)   # install.packages("car") if needed
load("Data/stable_crop_final_data_17-12-2026.Rdata"); df <- analysis_data

crop <- "Wheat"
d <- df[df[[crop]] > 0 & df[[paste0(crop, "_Production")]] >= 1000, ]
d <- d[ave(d$Year, d$Country, FUN = length) >= 10, ]   # keep countries with 10+ years
d$yield <- d[[crop]]

# Country dummies: compare each country with itself over time
m <- lm(log(yield) ~ avg_temp + log(pesticides_tonnes) + log(GDP_per_capita) +
          log(Population) + Life_expectancy + Year + factor(Country), data = d)

res <- coeftest(m, vcov. = vcovCL, cluster = d$Country)   # cluster-robust standard errors by country
print(round(res[2:7, ], 4))
cat("rows:", nobs(m), " countries:", length(unique(d$Country)), "\n")
print(round(vif(m), 1))
plot(fitted(m), resid(m)); abline(h = 0)

######################################################################
# STEP 1b: Check multicollinearity and try a simpler model
######################################################################

# VIF using only within-country changes (above 5-10 is a problem)
X <- data.frame(temp = d$avg_temp, pest = log(d$pesticides_tonnes),
                gdp = log(d$GDP_per_capita), pop = log(d$Population),
                life = d$Life_expectancy, year = d$Year)
Xw <- as.data.frame(lapply(X, function(v) v - ave(v, d$Country)))
print(round(diag(solve(cor(Xw))), 1))

# Simpler model without Population and Life expectancy
m2 <- update(m, . ~ . - log(Population) - Life_expectancy)
print(round(coeftest(m2, vcov. = vcovCL, cluster = d$Country)[2:5, ], 4))

plot(fitted(m2), resid(m2)); abline(h = 0)

######################################################################
# STEP 2: Simpler model (country fixed effects + year trend) for all 6 crops
######################################################################

# Show the largest negative outlier of the wheat model (run before the loop)
print(d[which.min(resid(m2)), c("Country", "Year", "yield")])

# Same simple model for all 6 crops
out <- list()
for (crop in crops_list) {
  d <- df[df[[crop]] > 0 & df[[paste0(crop, "_Production")]] >= 1000, ]
  d <- d[ave(d$Year, d$Country, FUN = length) >= 10, ]
  d$yield <- d[[crop]]
  m2 <- lm(log(yield) ~ avg_temp + log(pesticides_tonnes) + log(GDP_per_capita) +
             Year + factor(Country), data = d)
  res <- coeftest(m2, vcov. = vcovCL, cluster = d$Country)
  out[[crop]] <- data.frame(crop, term = rownames(res)[2:5],
                            estimate = round(res[2:5, 1], 4), p = round(res[2:5, 4], 3),
                            rows = nobs(m2), countries = length(unique(d$Country)))
}
results <- do.call(rbind, out)
print(results, row.names = FALSE)
write.csv(results, "step2_yield_results.csv", row.names = FALSE)

######################################################################
# STEP 3: Rainfall (one value per country, so compare country averages)
######################################################################

# Rainfall vs average yield, one point per country
for (crop in crops_list) {
  d <- df[df[[crop]] > 0 & df[[paste0(crop, "_Production")]] >= 1000, ]
  d <- d[ave(d$Year, d$Country, FUN = length) >= 10, ]
  a <- aggregate(cbind(yield = d[[crop]], rain = d$average_rain_fall_mm_per_year),
                 list(Country = d$Country), mean)
  r <- cor.test(a$rain, a$yield, method = "spearman", exact = FALSE)
  cat(crop, "| countries =", nrow(a), "| rho =", round(r$estimate, 2),
      "| p =", round(r$p.value, 3), "\n")
}

######################################################################
# STEP 4: Robustness checks
# Defines get_d() and run(), which later steps also use
######################################################################

get_d <- function(crop, drop = NULL) {
  d <- df[df[[crop]] > 0 & df[[paste0(crop, "_Production")]] >= 1000, ]
  d <- d[ave(d$Year, d$Country, FUN = length) >= 10 & !d$Country %in% drop, ]
  d$yield <- d[[crop]]
  d
}
run <- function(d) {
  m <- lm(log(yield) ~ avg_temp + log(pesticides_tonnes) + log(GDP_per_capita) +
            Year + factor(Country), data = d)
  coeftest(m, vcov. = vcovCL, cluster = d$Country)[2:5, c(1, 4)]   # estimate, p
}

# 1. Without countries that have long flat pesticide series
flat <- c("Lebanon", "Pakistan", "Azerbaijan", "India")
for (crop in crops_list) { cat("\n", crop, "\n"); print(round(run(get_d(crop, flat)), 3)) }

# 2. Leave one country out
for (x in list(c("Sugar_cane", "avg_temp"), c("Potatoes", "log(GDP_per_capita)"))) {
  d <- get_d(x[1])
  for (cn in unique(d$Country)) {
    r <- run(d[d$Country != cn, ])
    cat(x[1], x[2], "| without", cn, "| est", round(r[x[2], 1], 3), "| p", round(r[x[2], 2], 3), "\n")
  }
}

######################################################################
# STEP 5: R-squared, adjusted R-squared and within-country R-squared
######################################################################

for (crop in crops_list) {
  d <- get_d(crop)
  full <- lm(log(yield) ~ avg_temp + log(pesticides_tonnes) + log(GDP_per_capita) +
               Year + factor(Country), data = d)
  base <- lm(log(yield) ~ factor(Country), data = d)   # country differences only
  
  cat(crop, "| R2 =", round(summary(full)$r.squared, 3),
      "| adj R2 =", round(summary(full)$adj.r.squared, 3),
      "| within R2 =", round(1 - deviance(full) / deviance(base), 3), "\n")
}

######################################################################
# STEP 6: Add variables one at a time (models M1 to M6), compare AIC and BIC
######################################################################

library(sandwich); library(lmtest)
load("Data/stable_crop_final_data_17-12-2026.Rdata"); df <- analysis_data

# scale using within-country changes (matches the country-dummy model)
z <- function(v, g) { w <- v - ave(v, g); w / sd(w) }
vars <- c("year", "temp", "pest", "gdp", "pop", "life")   # added one by one
rows <- list(); models <- list(); coefs <- list()

for (crop in crops_list) {
  # 1. which rows are used and why others are dropped
  grown <- df[[crop]] > 0
  big   <- grown & df[[paste0(crop, "_Production")]] >= 1000
  keep  <- big & ave(as.numeric(big), df$Country, FUN = sum) >= 10
  rows[[crop]] <- data.frame(crop, total = nrow(df), yield_zero = sum(!grown),
                             small_production = sum(grown & !big), under_10_years = sum(big & !keep), used = sum(keep),
                             countries_out = paste(setdiff(unique(df$Country), df$Country[keep]), collapse = "; "))
  
  # 2. transform and scale
  d <- df[keep, ]; g <- d$Country
  s <- data.frame(Country = g, y = log(d[[crop]]),
                  year = z(d$Year, g), temp = z(d$avg_temp, g), pest = z(log(d$pesticides_tonnes), g),
                  gdp = z(log(d$GDP_per_capita), g), pop = z(log(d$Population), g),
                  life = z(d$Life_expectancy, g))
  
  # 3. M1 to M6
  base <- lm(y ~ factor(Country), data = s)
  for (k in 1:6) {
    m <- lm(reformulate(c("factor(Country)", vars[1:k]), "y"), data = s)
    V <- vcovCL(m, cluster = s$Country)
    models[[paste(crop, k)]] <- data.frame(crop, model = paste0("M", k),
                                           R2 = round(summary(m)$r.squared, 3),
                                           within_R2 = round(1 - deviance(m) / deviance(base), 3),
                                           AIC = round(AIC(m), 1), BIC = round(BIC(m), 1),
                                           model_p = signif(waldtest(base, m, vcov = V)[2, "Pr(>F)"], 3),
                                           max_VIF = if (k == 1) 1 else round(max(diag(solve(cor(s[vars[1:k]])))), 1))
    ct <- coeftest(m, vcov. = V)[vars[1:k], , drop = FALSE]
    coefs[[paste(crop, k)]] <- data.frame(crop, model = paste0("M", k), term = vars[1:k],
                                          estimate = round(ct[, 1], 4), p = round(ct[, 4], 4))
  }
}
rows <- do.call(rbind, rows); models <- do.call(rbind, models); coefs <- do.call(rbind, coefs)
print(rows, row.names = FALSE); print(models, row.names = FALSE)
print(coefs[coefs$model == "M6", ], row.names = FALSE)
write.csv(rows, "rows_used.csv", row.names = FALSE)
write.csv(models, "model_comparison.csv", row.names = FALSE)
write.csv(coefs, "all_coefficients.csv", row.names = FALSE)
print(coefs[coefs$model == "M4", ], row.names = FALSE)

######################################################################
# STEP 7: Residual plots and largest outlier for each crop
######################################################################

# One PDF page with 6 residual plots. Needs get_d() from STEP 4.
pdf("residuals_M4.pdf", width = 10, height = 7); par(mfrow = c(2, 3))
for (crop in crops_list) {
  d <- get_d(crop)
  m <- lm(log(yield) ~ avg_temp + log(pesticides_tonnes) + log(GDP_per_capita) +
            Year + factor(Country), data = d)
  plot(fitted(m), resid(m), main = crop); abline(h = 0)
  i <- which.max(abs(resid(m)))
  cat(crop, "| outlier:", d$Country[i], d$Year[i], "| residual:", round(resid(m)[i], 2), "\n")
}
dev.off()

# Each country gets its own time trend

######################################################################
# STEP 8: Robustness check: a separate time trend for each country
######################################################################

for (crop in crops_list) {
  d <- get_d(crop)
  m <- lm(log(yield) ~ avg_temp + log(pesticides_tonnes) + log(GDP_per_capita) +
            factor(Country) * Year, data = d)
  res <- coeftest(m, vcov. = vcovCL, cluster = d$Country)
  cat("\n", crop, "\n")
  print(round(res[c("avg_temp", "log(pesticides_tonnes)", "log(GDP_per_capita)"), c(1, 4)], 4))
}

# Actual yield at each outlier point
for (crop in crops_list) {
  d <- get_d(crop)
  m <- lm(log(yield) ~ avg_temp + log(pesticides_tonnes) + log(GDP_per_capita) +
            Year + factor(Country), data = d)
  i <- which.max(abs(resid(m)))
  cat(crop, "|", d$Country[i], d$Year[i], "| yield:", d$yield[i], "\n")
}

######################################################################
# STEP 9: Final request: all variables together with country AND year fixed effects
######################################################################

library(sandwich); library(lmtest)
load("Data/stable_crop_final_data_17-12-2026.Rdata"); df <- analysis_data

vars <- c("avg_temp", "log(pesticides_tonnes)", "log(GDP_per_capita)",
          "log(Population)", "Life_expectancy")
out <- list()

for (crop in crops_list) {
  # keep grown crops, production >= 1000 tonnes, countries with 10+ years
  d <- df[df[[crop]] > 0 & df[[paste0(crop, "_Production")]] >= 1000, ]
  d <- d[ave(d$Year, d$Country, FUN = length) >= 10, ]
  d$yield <- d[[crop]]
  
  # all variables together + country and year fixed effects
  m <- lm(reformulate(c(vars, "factor(Country)", "factor(Year)"), "log(yield)"), data = d)
  res <- coeftest(m, vcov. = vcovCL, cluster = d$Country)
  
  # within R2: what the variables add beyond country and year
  base <- lm(log(yield) ~ factor(Country) + factor(Year), data = d)
  out[[crop]] <- data.frame(crop, term = vars,
                            estimate = round(res[vars, 1], 4), p = round(res[vars, 4], 4),
                            R2 = round(summary(m)$r.squared, 3),
                            within_R2 = round(1 - deviance(m) / deviance(base), 3),
                            rows = nobs(m), countries = length(unique(d$Country)))
}

twoway <- do.call(rbind, out)
print(twoway, row.names = FALSE)
write.csv(twoway, "twoway_results.csv", row.names = FALSE)
