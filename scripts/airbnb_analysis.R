################################################################################
# ============================================================
# NYC Airbnb Pricing Strategy & Market Analysis
# Developed by: Anagha Kuzikktil
# Sacramento State | May 2026
#
# Statistical Analysis of 20,758 Airbnb Listings
#
# Methods:
# - Descriptive Statistics
# - Exploratory Data Analysis
# - Continuous and Categorical Variable Analysis
# - Hypothesis Testing
# - Regression Analysis
# - Model Diagnostics
# - IQR-Based Outlier Filtering
# ============================================================
################################################################################

# ============================================================================
# 1. SETUP
# ============================================================================

# Install only if needed:
# install.packages("readxl")
# install.packages("tidyverse")
# install.packages("car")

library(readxl)
library(tidyverse)
library(car)

# Save plots and results to Desktop folder
output_dir <- file.path(path.expand("~/Desktop"), "MSBA205_Airbnb_Output")

if (!dir.exists(output_dir)) {
  dir.create(output_dir, recursive = TRUE)
}

cat("All plots and results will be saved to:\n", output_dir, "\n\n")

# Helper function to save plots
save_plot <- function(filename, plot_code, width = 1000, height = 700) {
  png(filename = file.path(output_dir, filename), width = width, height = height)
  eval(substitute(plot_code))
  dev.off()
}

# Helper function for numeric conversion
to_num <- function(x) {
  suppressWarnings(readr::parse_number(as.character(x)))
}

# ============================================================================
# 2. LOAD AND CLEAN DATA
# ============================================================================

cat("Please select your NYC Airbnb Excel dataset.\n")
file_path <- file.choose()

airbnb_raw <- read_excel(file_path)
airbnb_raw <- as.data.frame(airbnb_raw)

cat("\nOriginal dataset dimensions:\n")
print(dim(airbnb_raw))

cat("\nFirst rows:\n")
print(head(airbnb_raw))

cat("\nStructure:\n")
str(airbnb_raw)

airbnb <- airbnb_raw %>%
  mutate(
    price = to_num(price),
    reviews_per_month = to_num(reviews_per_month),
    rating_num = to_num(rating),
    bedrooms_num = case_when(
      str_to_lower(as.character(bedrooms)) == "studio" ~ 0,
      TRUE ~ to_num(bedrooms)
    ),
    baths_num = to_num(baths),
    beds_num = to_num(beds),
    room_type = as.factor(room_type),
    neighbourhood_group = as.factor(neighbourhood_group)
  ) %>%
  filter(!is.na(price), price > 0) %>%
  mutate(log_price = log(price)) %>%
  droplevels()

# Set reference groups for easier interpretation
if ("Private room" %in% levels(airbnb$room_type)) {
  airbnb$room_type <- relevel(airbnb$room_type, ref = "Private room")
}

if ("Bronx" %in% levels(airbnb$neighbourhood_group)) {
  airbnb$neighbourhood_group <- relevel(airbnb$neighbourhood_group, ref = "Bronx")
}

cat("\nCleaned dataset rows:", nrow(airbnb), "\n")

# ============================================================================
# 3. DESCRIPTIVE STATISTICS
# ============================================================================

cat("\n", strrep("=", 80), "\n")
cat("SECTION 1: DESCRIPTIVE STATISTICS\n")
cat(strrep("=", 80), "\n\n")

cat("Response Variable: Price\n")
print(summary(airbnb$price))
cat("Standard Deviation of Price: $", round(sd(airbnb$price, na.rm = TRUE), 2), "\n")
cat("IQR of Price: $", round(IQR(airbnb$price, na.rm = TRUE), 2), "\n\n")

cat("Log Price Summary:\n")
print(summary(airbnb$log_price))
cat("Standard Deviation of Log Price:", round(sd(airbnb$log_price, na.rm = TRUE), 4), "\n\n")

cat("Room Type Counts and Percentages:\n")
print(table(airbnb$room_type))
print(round(prop.table(table(airbnb$room_type)) * 100, 2))

cat("\nNeighbourhood Group Counts and Percentages:\n")
print(table(airbnb$neighbourhood_group))
print(round(prop.table(table(airbnb$neighbourhood_group)) * 100, 2))

# ============================================================================
# 4. VISUALIZATIONS
# ============================================================================

cat("\n", strrep("=", 80), "\n")
cat("SECTION 2: VISUALIZATIONS\n")
cat(strrep("=", 80), "\n\n")

save_plot("01_hist_price.png", {
  hist(
    airbnb$price,
    main = paste0("Distribution of Airbnb Prices, n = ", nrow(airbnb)),
    xlab = "Price ($)",
    ylab = "Frequency",
    col = "steelblue",
    breaks = 50
  )
})

save_plot("02_hist_log_price.png", {
  hist(
    airbnb$log_price,
    main = paste0("Distribution of Log Airbnb Prices, n = ", nrow(airbnb)),
    xlab = "Log Price",
    ylab = "Frequency",
    col = "lightgreen",
    breaks = 50
  )
})

save_plot("03_boxplot_price_room_type.png", {
  boxplot(
    price ~ room_type,
    data = airbnb,
    main = "Price Distribution by Room Type",
    xlab = "Room Type",
    ylab = "Price ($)",
    col = "lightblue",
    las = 2
  )
})

save_plot("04_boxplot_price_borough.png", {
  boxplot(
    price ~ neighbourhood_group,
    data = airbnb,
    main = "Price Distribution by Borough",
    xlab = "Borough",
    ylab = "Price ($)",
    col = "lightcoral",
    las = 2
  )
})

save_plot("05_bar_room_type.png", {
  barplot(
    table(airbnb$room_type),
    main = "Number of Listings by Room Type",
    xlab = "Room Type",
    ylab = "Count",
    col = "coral",
    las = 2
  )
})

save_plot("06_bar_borough.png", {
  barplot(
    table(airbnb$neighbourhood_group),
    main = "Number of Listings by Borough",
    xlab = "Borough",
    ylab = "Count",
    col = "orange",
    las = 2
  )
})

save_plot("07_pie_room_type.png", {
  pie(
    table(airbnb$room_type),
    main = "Market Share by Room Type",
    labels = paste0(
      names(table(airbnb$room_type)),
      " (",
      table(airbnb$room_type),
      ")"
    )
  )
})

cat("Main visualizations saved.\n")

# ============================================================================
# 5. CONTINUOUS VARIABLE ANALYSIS: CORRELATION, SRM, MRM
# ============================================================================

cat("\n", strrep("=", 80), "\n")
cat("SECTION 3: CONTINUOUS VARIABLE ANALYSIS\n")
cat(strrep("=", 80), "\n\n")

save_plot("08_scatter_price_reviews.png", {
  plot(
    airbnb$reviews_per_month,
    airbnb$price,
    main = "Price vs Reviews Per Month",
    xlab = "Reviews Per Month",
    ylab = "Price ($)",
    pch = 16,
    col = rgb(0, 0, 1, 0.25)
  )
})

save_plot("09_scatter_log_price_reviews.png", {
  plot(
    airbnb$reviews_per_month,
    airbnb$log_price,
    main = "Log Price vs Reviews Per Month",
    xlab = "Reviews Per Month",
    ylab = "Log Price",
    pch = 16,
    col = rgb(0, 0.5, 0, 0.25)
  )
})

cat("\nCorrelation Test: Price vs Reviews Per Month\n")
cor_price_reviews <- cor.test(
  airbnb$price,
  airbnb$reviews_per_month,
  use = "complete.obs"
)
print(cor_price_reviews)

cat("\nCorrelation Test: Log Price vs Reviews Per Month\n")
cor_log_price_reviews <- cor.test(
  airbnb$log_price,
  airbnb$reviews_per_month,
  use = "complete.obs"
)
print(cor_log_price_reviews)

cat("\nSimple Regression Model: Price ~ Reviews Per Month\n")
srm_price <- lm(price ~ reviews_per_month, data = airbnb)
print(summary(srm_price))

save_plot("10_srm_price_diagnostics.png", {
  par(mfrow = c(2, 2))
  plot(srm_price)
  par(mfrow = c(1, 1))
})

cat("\nSimple Regression Model: Log Price ~ Reviews Per Month\n")
srm_log_price <- lm(log_price ~ reviews_per_month, data = airbnb)
print(summary(srm_log_price))

save_plot("11_srm_log_price_diagnostics.png", {
  par(mfrow = c(2, 2))
  plot(srm_log_price)
  par(mfrow = c(1, 1))
})

cat("\nMultiple Regression Model: Price as Response\n")
mrm_price <- lm(
  price ~ reviews_per_month + bedrooms_num + baths_num + beds_num +
    neighbourhood_group + room_type + rating_num,
  data = airbnb
)
print(summary(mrm_price))

cat("\nVIF for MRM Price Model:\n")
print(vif(mrm_price))

save_plot("12_mrm_price_diagnostics.png", {
  par(mfrow = c(2, 2))
  plot(mrm_price)
  par(mfrow = c(1, 1))
})

cat("\nMultiple Regression Model: Log Price as Response\n")
mrm_log_price <- lm(
  log_price ~ reviews_per_month + bedrooms_num + baths_num + beds_num +
    neighbourhood_group + room_type + rating_num,
  data = airbnb
)
print(summary(mrm_log_price))

cat("\nVIF for MRM Log Price Model:\n")
print(vif(mrm_log_price))

save_plot("13_mrm_log_price_diagnostics.png", {
  par(mfrow = c(2, 2))
  plot(mrm_log_price)
  par(mfrow = c(1, 1))
})

# Compare SRM and MRM using the same rows
cat("\nModel Comparison: SRM vs MRM using same complete dataset\n")

model_compare_data <- airbnb %>%
  filter(
    !is.na(price),
    !is.na(reviews_per_month),
    !is.na(bedrooms_num),
    !is.na(baths_num),
    !is.na(beds_num),
    !is.na(neighbourhood_group),
    !is.na(room_type),
    !is.na(rating_num)
  ) %>%
  droplevels()

srm_compare <- lm(price ~ reviews_per_month, data = model_compare_data)

mrm_compare <- lm(
  price ~ reviews_per_month + bedrooms_num + baths_num + beds_num +
    neighbourhood_group + room_type + rating_num,
  data = model_compare_data
)

print(anova(srm_compare, mrm_compare))

# ============================================================================
# 6. CATEGORICAL VARIABLE ANALYSIS
# t-test, ANOVA, Tukey, Bonferroni, Chi-square, ANCOVA
# ============================================================================

cat("\n", strrep("=", 80), "\n")
cat("SECTION 4: CATEGORICAL VARIABLE ANALYSIS\n")
cat(strrep("=", 80), "\n\n")

# -----------------------
# T-test
# -----------------------

cat("\nT-Test: Entire Home/Apt vs Private Room\n")

room_compare <- airbnb %>%
  filter(room_type %in% c("Entire home/apt", "Private room")) %>%
  droplevels()

print(
  room_compare %>%
    group_by(room_type) %>%
    summarize(
      n = n(),
      mean_price = mean(price, na.rm = TRUE),
      median_price = median(price, na.rm = TRUE),
      sd_price = sd(price, na.rm = TRUE),
      .groups = "drop"
    )
)

t_test_room <- t.test(price ~ room_type, data = room_compare)
print(t_test_room)

cat("\nLevene Test for Equal Variances: T-Test Groups\n")
print(leveneTest(price ~ room_type, data = room_compare))

# -----------------------
# ANOVA: Room Type
# -----------------------

cat("\nANOVA: Price by Room Type\n")
anova_room <- aov(price ~ room_type, data = airbnb)
print(summary(anova_room))

cat("\nLevene Test: Price by Room Type\n")
print(leveneTest(price ~ room_type, data = airbnb))

save_plot("14_anova_room_type_diagnostics.png", {
  par(mfrow = c(2, 2))
  plot(anova_room)
  par(mfrow = c(1, 1))
})

cat("\nTukey HSD: Room Type\n")
tukey_room <- TukeyHSD(anova_room)
print(tukey_room)

save_plot("15_tukey_room_type.png", {
  plot(tukey_room)
  title("Tukey HSD: Room Type")
})

cat("\nBonferroni Pairwise Comparisons: Room Type\n")
bonf_room <- pairwise.t.test(
  airbnb$price,
  airbnb$room_type,
  p.adjust.method = "bonferroni"
)
print(bonf_room)

# -----------------------
# ANOVA: Borough
# -----------------------

cat("\nANOVA: Price by Borough\n")
anova_borough <- aov(price ~ neighbourhood_group, data = airbnb)
print(summary(anova_borough))

cat("\nLevene Test: Price by Borough\n")
print(leveneTest(price ~ neighbourhood_group, data = airbnb))

cat("\nTukey HSD: Borough\n")
tukey_borough <- TukeyHSD(anova_borough)
print(tukey_borough)

save_plot("16_tukey_borough.png", {
  plot(tukey_borough)
  title("Tukey HSD: Borough")
})

cat("\nBonferroni Pairwise Comparisons: Borough\n")
bonf_borough <- pairwise.t.test(
  airbnb$price,
  airbnb$neighbourhood_group,
  p.adjust.method = "bonferroni"
)
print(bonf_borough)

# -----------------------
# Chi-square
# -----------------------

cat("\nChi-Square Test: Room Type vs Borough\n")

contingency_room_borough <- table(
  airbnb$room_type,
  airbnb$neighbourhood_group
)

print(contingency_room_borough)

chi_room_borough <- chisq.test(contingency_room_borough)
print(chi_room_borough)

cat("\nExpected Counts:\n")
print(round(chi_room_borough$expected, 2))

cat("\nMinimum Expected Count:\n")
print(min(chi_room_borough$expected))

save_plot("17_mosaic_room_type_borough.png", {
  mosaicplot(
    contingency_room_borough,
    main = "Mosaic Plot: Room Type vs Borough",
    xlab = "Room Type",
    ylab = "Borough",
    color = TRUE
  )
})

# -----------------------
# ANCOVA
# -----------------------

cat("\nANCOVA: Price by Room Type, Controlling for Rating and Reviews\n")

ancova_price <- aov(
  price ~ room_type + rating_num + reviews_per_month,
  data = airbnb
)
print(summary(ancova_price))

save_plot("18_ancova_price_diagnostics.png", {
  par(mfrow = c(2, 2))
  plot(ancova_price)
  par(mfrow = c(1, 1))
})

cat("\nANCOVA: Log Price by Room Type, Controlling for Rating and Reviews\n")

ancova_log_price <- aov(
  log_price ~ room_type + rating_num + reviews_per_month,
  data = airbnb
)
print(summary(ancova_log_price))

# ============================================================================
# 7. FILTERED DATA ANALYSIS USING IQR OUTLIER RULE
# ============================================================================

cat("\n", strrep("=", 80), "\n")
cat("SECTION 5: FILTERED DATA ANALYSIS\n")
cat(strrep("=", 80), "\n\n")

airbnb_model_ready <- airbnb %>%
  filter(
    !is.na(price),
    !is.na(log_price),
    !is.na(reviews_per_month),
    !is.na(bedrooms_num),
    !is.na(baths_num),
    !is.na(beds_num),
    !is.na(rating_num),
    !is.na(room_type),
    !is.na(neighbourhood_group)
  ) %>%
  droplevels()

Q1 <- quantile(airbnb_model_ready$price, 0.25, na.rm = TRUE)
Q3 <- quantile(airbnb_model_ready$price, 0.75, na.rm = TRUE)
IQR_value <- Q3 - Q1
upper_bound <- Q3 + 1.5 * IQR_value

cat("IQR Outlier Rule:\n")
cat("Q1: $", round(Q1, 2), "\n")
cat("Q3: $", round(Q3, 2), "\n")
cat("IQR: $", round(IQR_value, 2), "\n")
cat("Upper Bound: $", round(upper_bound, 2), "\n\n")

airbnb_clean <- airbnb_model_ready %>%
  filter(price <= upper_bound) %>%
  droplevels()

cat("Original rows:", nrow(airbnb), "\n")
cat("Model-ready rows:", nrow(airbnb_model_ready), "\n")
cat("Filtered rows:", nrow(airbnb_clean), "\n")
cat("Rows removed:", nrow(airbnb_model_ready) - nrow(airbnb_clean), "\n\n")

cat("Filtered Price Summary:\n")
print(summary(airbnb_clean$price))
cat("Filtered Price SD: $", round(sd(airbnb_clean$price, na.rm = TRUE), 2), "\n")

save_plot("19_hist_filtered_price.png", {
  hist(
    airbnb_clean$price,
    main = paste0("Filtered Distribution of Airbnb Prices, n = ", nrow(airbnb_clean)),
    xlab = "Price ($)",
    ylab = "Frequency",
    col = "coral",
    breaks = 50
  )
})

save_plot("20_boxplot_filtered_room_type.png", {
  boxplot(
    price ~ room_type,
    data = airbnb_clean,
    main = "Filtered Price by Room Type",
    xlab = "Room Type",
    ylab = "Price ($)",
    col = "lightblue",
    las = 2
  )
})

cat("\nFiltered MRM: Price as Response\n")
mrm_filtered <- lm(
  price ~ reviews_per_month + bedrooms_num + baths_num + beds_num +
    neighbourhood_group + room_type + rating_num,
  data = airbnb_clean
)
print(summary(mrm_filtered))

cat("\nVIF for Filtered MRM:\n")
print(vif(mrm_filtered))

save_plot("21_mrm_filtered_diagnostics.png", {
  par(mfrow = c(2, 2))
  plot(mrm_filtered)
  par(mfrow = c(1, 1))
})

cat("\nFiltered MRM: Log Price as Response\n")
mrm_log_filtered <- lm(
  log_price ~ reviews_per_month + bedrooms_num + baths_num + beds_num +
    neighbourhood_group + room_type + rating_num,
  data = airbnb_clean
)
print(summary(mrm_log_filtered))

save_plot("22_mrm_log_filtered_diagnostics.png", {
  par(mfrow = c(2, 2))
  plot(mrm_log_filtered)
  par(mfrow = c(1, 1))
})

cat("\nFiltered ANOVA: Price by Room Type\n")
anova_room_filtered <- aov(price ~ room_type, data = airbnb_clean)
print(summary(anova_room_filtered))

cat("\nFiltered Tukey HSD: Room Type\n")
tukey_room_filtered <- TukeyHSD(anova_room_filtered)
print(tukey_room_filtered)

save_plot("23_tukey_room_type_filtered.png", {
  plot(tukey_room_filtered)
  title("Tukey HSD: Room Type - Filtered Data")
})

cat("\nFiltered Chi-Square: Room Type vs Borough\n")
contingency_filtered <- table(
  airbnb_clean$room_type,
  airbnb_clean$neighbourhood_group
)

chi_filtered <- chisq.test(contingency_filtered)
print(chi_filtered)

cat("\nMinimum Expected Count, Filtered Chi-Square:\n")
print(min(chi_filtered$expected))

cat("\nFiltered ANCOVA: Price by Room Type, Controlling for Rating and Reviews\n")
ancova_filtered <- aov(
  price ~ room_type + rating_num + reviews_per_month,
  data = airbnb_clean
)
print(summary(ancova_filtered))

# ============================================================================
# 8. COMPARISON TABLE
# ============================================================================

cat("\n", strrep("=", 80), "\n")
cat("SECTION 6: COMPARISON TABLE\n")
cat(strrep("=", 80), "\n\n")

comparison_table <- data.frame(
  Metric = c(
    "Sample Size",
    "Mean Price",
    "Median Price",
    "Standard Deviation",
    "SRM R-squared",
    "MRM R-squared",
    "Log MRM R-squared",
    "Room Type ANOVA p-value",
    "Chi-Square p-value"
  ),
  Full_Data = c(
    nrow(airbnb),
    paste0("$", round(mean(airbnb$price, na.rm = TRUE), 2)),
    paste0("$", round(median(airbnb$price, na.rm = TRUE), 2)),
    paste0("$", round(sd(airbnb$price, na.rm = TRUE), 2)),
    paste0(round(summary(srm_price)$r.squared * 100, 2), "%"),
    paste0(round(summary(mrm_price)$r.squared * 100, 2), "%"),
    paste0(round(summary(mrm_log_price)$r.squared * 100, 2), "%"),
    format.pval(summary(anova_room)[[1]][["Pr(>F)"]][1], digits = 4),
    format.pval(chi_room_borough$p.value, digits = 4)
  ),
  Filtered_Data = c(
    nrow(airbnb_clean),
    paste0("$", round(mean(airbnb_clean$price, na.rm = TRUE), 2)),
    paste0("$", round(median(airbnb_clean$price, na.rm = TRUE), 2)),
    paste0("$", round(sd(airbnb_clean$price, na.rm = TRUE), 2)),
    "See full-data SRM",
    paste0(round(summary(mrm_filtered)$r.squared * 100, 2), "%"),
    paste0(round(summary(mrm_log_filtered)$r.squared * 100, 2), "%"),
    format.pval(summary(anova_room_filtered)[[1]][["Pr(>F)"]][1], digits = 4),
    format.pval(chi_filtered$p.value, digits = 4)
  )
)

print(comparison_table)

# ============================================================================
# 9. SAVE RESULTS TO TEXT FILE
# ============================================================================

sink(file.path(output_dir, "MSBA205_Complete_Analysis_Results.txt"))

cat(strrep("=", 80), "\n")
cat("MSBA205 GROUP PROJECT: NYC AIRBNB PRICE ANALYSIS RESULTS\n")
cat("Authors: Anagha Kuzikktil & Matthew Moreno\n")
cat(strrep("=", 80), "\n\n")

cat("DATASET OVERVIEW\n")
cat("Original rows:", nrow(airbnb_raw), "\n")
cat("Cleaned rows:", nrow(airbnb), "\n")
cat("Filtered rows:", nrow(airbnb_clean), "\n\n")

cat(strrep("=", 80), "\n")
cat("DESCRIPTIVE STATISTICS\n")
cat(strrep("=", 80), "\n")
cat("\nPrice Summary:\n")
print(summary(airbnb$price))
cat("\nRoom Type Counts:\n")
print(table(airbnb$room_type))
cat("\nBorough Counts:\n")
print(table(airbnb$neighbourhood_group))

cat("\n", strrep("=", 80), "\n")
cat("CORRELATION AND SRM\n")
cat(strrep("=", 80), "\n")
print(cor_price_reviews)
print(summary(srm_price))

cat("\n", strrep("=", 80), "\n")
cat("MULTIPLE REGRESSION MODELS\n")
cat(strrep("=", 80), "\n")
cat("\nMRM: Price Response\n")
print(summary(mrm_price))
cat("\nMRM: Log Price Response\n")
print(summary(mrm_log_price))
cat("\nFiltered MRM: Price Response\n")
print(summary(mrm_filtered))
cat("\nFiltered MRM: Log Price Response\n")
print(summary(mrm_log_filtered))

cat("\n", strrep("=", 80), "\n")
cat("CATEGORICAL TESTS\n")
cat(strrep("=", 80), "\n")
cat("\nT-Test: Entire Home/Apt vs Private Room\n")
print(t_test_room)
cat("\nANOVA: Room Type\n")
print(summary(anova_room))
cat("\nTukey: Room Type\n")
print(tukey_room)
cat("\nBonferroni: Room Type\n")
print(bonf_room)
cat("\nANOVA: Borough\n")
print(summary(anova_borough))
cat("\nChi-Square: Room Type vs Borough\n")
print(chi_room_borough)
cat("\nANCOVA\n")
print(summary(ancova_price))

cat("\n", strrep("=", 80), "\n")
cat("COMPARISON TABLE\n")
cat(strrep("=", 80), "\n")
print(comparison_table)

cat("\n", strrep("=", 80), "\n")
cat("NOTES FOR REPORT AND PPT\n")
cat(strrep("=", 80), "\n")
cat("1. Use Price as the main response variable.\n")
cat("2. Use Log Price as a supporting model because Price is right-skewed.\n")
cat("3. Discuss assumptions using the saved diagnostic plots.\n")
cat("4. Discuss VIF for multicollinearity in MRM.\n")
cat("5. Discuss Chi-square expected counts.\n")
cat("6. Create the model diagram or flowchart separately for the report/PPT.\n")

sink()

cat("\nAnalysis complete.\n")
cat("All plots and results were saved to:\n", output_dir, "\n")

