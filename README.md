
# NYC Airbnb Pricing Strategy & Market Analysis

![R](https://img.shields.io/badge/R-Statistical%20Analysis-276DC3)
![Dataset](https://img.shields.io/badge/Dataset-20%2C758%20Listings-FF5A5F)
![Visualizations](https://img.shields.io/badge/Visualizations-23-orange)
![Status](https://img.shields.io/badge/Status-Completed-success)

## Project Overview

This project investigates the key factors associated with Airbnb nightly listing prices across New York City's five boroughs using statistical analysis in R.

The study evaluates property characteristics, geographic location, room type, guest ratings, and review activity to identify meaningful pricing patterns and develop evidence-based recommendations for Airbnb hosts.

## Business Problem

Airbnb hosts operate in a competitive rental market where pricing decisions directly influence revenue opportunities and competitive positioning.

The objective of this project is to answer:

**Which listing characteristics are significantly associated with Airbnb nightly prices, and how can hosts use these insights to develop competitive pricing strategies?**

## Project Highlights

| Metric | Result |
|---|---:|
| Original dataset | 20,758 listings |
| Model-ready observations | 16,997 |
| Filtered observations | 15,892 |
| NYC boroughs analyzed | 5 |
| Statistical visualizations | 23 |
| Median nightly price | $125.00 |
| Mean nightly price | $187.78 |
| Filtered log-price model R² | 38.01% |

## Tools & Technologies

- R
- RStudio
- Microsoft Excel
- tidyverse
- ggplot2
- readxl
- car
- Git & GitHub

## Dataset

**Dataset:** New York City Airbnb Listings 2024

**Reported source:** [Inside Airbnb](https://insideairbnb.com/)

The dataset covers all five NYC boroughs: Manhattan, Brooklyn, Queens, Bronx, and Staten Island.

### Variables Analyzed

| Variable | Data Type | Role |
|---|---|---|
| Nightly price | Continuous | Response |
| Log price | Continuous | Transformed response |
| Reviews per month | Continuous | Predictor |
| Bedrooms | Numeric | Predictor |
| Bathrooms | Numeric | Predictor |
| Beds | Numeric | Predictor |
| Guest rating | Numeric | Predictor |
| Room type | Categorical | Predictor |
| Borough | Categorical | Predictor |

## Analytical Workflow

### 1. Data Cleaning & Preparation

- Converted raw variables into appropriate data types.
- Recoded studio apartments to zero bedrooms.
- Handled missing values and invalid prices.
- Applied complete-case selection for regression analysis.
- Identified extreme observations using the IQR method.
- Created a natural logarithmic transformation of nightly price.

### 2. Exploratory Data Analysis

- Descriptive statistics
- Frequency distributions
- Market segmentation
- Price distribution analysis
- Outlier identification
- Comparative visualizations

### 3. Continuous Variable Analysis

- Pearson correlation
- Simple linear regression
- Multiple linear regression
- Log-price regression
- Full and filtered dataset analysis

### 4. Categorical Variable Analysis

- Welch two-sample t-test
- One-way ANOVA
- Tukey HSD post-hoc testing
- Bonferroni correction
- Chi-square test of independence
- Analysis of covariance (ANCOVA)

### 5. Model Diagnostics

- Residuals vs. fitted values
- Normal Q-Q plots
- Scale-location plots
- Residuals vs. leverage
- Variance Inflation Factor (VIF)
- Levene's test

## Key Findings

### 1. Room Type and Pricing

Entire home and apartment listings had significantly higher average nightly prices than private rooms.

| Room Type | Average Nightly Price |
|---|---:|
| Entire home/apartment | $223.16 |
| Private room | $139.52 |
| Mean difference | $83.64 |

Welch t-test: p < 0.001.

The difference was statistically significant across multiple hypothesis tests.

### 2. Geographic Market Segmentation

| Borough | Number of Listings |
|---|---:|
| Manhattan | 8,038 |
| Brooklyn | 7,719 |
| Queens | 3,761 |
| Bronx | 949 |
| Staten Island | 291 |

Manhattan and Brooklyn accounted for approximately 76% of all listings.

The chi-square test identified a significant association between room type and borough.

- Chi-square statistic: 884.87
- Degrees of freedom: 12
- p-value < 0.001

These findings support geographically segmented pricing benchmarks.

### 3. Impact of Extreme Price Outliers

The original dataset contained nightly prices reaching $100,000, resulting in a heavily right-skewed distribution.

| Metric | Full Dataset | Filtered Dataset |
|---|---:|---:|
| Observations | 20,758 | 15,892 |
| Mean price | $187.78 | $135.45 |
| Median price | $125.00 | $120.00 |
| Standard deviation | $1,022.80 | $73.83 |

The analysis demonstrates why median-based and filtered pricing benchmarks can be more informative than raw market averages.

### 4. Regression Model Comparison

| Model | Observations | R² |
|---|---:|---:|
| Full raw-price model | 16,997 | 0.68% |
| Full log-price model | 16,997 | 40.67% |
| Filtered raw-price model | 15,892 | 34.24% |
| Filtered log-price model | 15,892 | 38.01% |

The filtered log-price model demonstrated improved diagnostic behavior and explained approximately 38% of the variation in log nightly price.

Raw-price and log-price R² values measure variation on different response scales and are not directly comparable as predictive accuracy metrics.

### 5. Adjusted Pricing Associations

Selected coefficients from the filtered raw-price multiple regression model:

| Listing Characteristic | Estimated Price Difference |
|---|---:|
| Manhattan vs. Bronx | +$43.94 |
| Brooklyn vs. Bronx | +$24.16 |
| Entire home vs. private room | +$48.51 |
| Hotel room vs. private room | +$110.10 |
| Additional bedroom | +$18.12 |
| One-unit increase in rating | +$25.54 |

These estimates represent statistical associations while holding other included predictors constant, rather than causal effects.

## Data Visualizations

The project includes 23 statistical visualizations covering:

- Raw and log-transformed price distributions
- Pricing by room type and borough
- Market composition
- Correlation analysis
- Regression diagnostics
- Tukey HSD confidence intervals
- Room type and borough associations
- Filtered price analysis

[Explore all visualizations](visualizations/)


### Market Distribution by Borough

![Listings by Borough](visualizations/06_bar_borough.png)

### Market Share by Room Type

![Room Type Distribution](visualizations/07_pie_room_type.png)

### Log-Transformed Price Distribution

![Log Price Distribution](visualizations/02_hist_log_price.png)

### Price Distribution After Outlier Filtering

![Filtered Price Distribution](visualizations/19_hist_filtered_price.png)

### Pricing Comparison by Room Type

![Price by Room Type](visualizations/20_boxplot_filtered_room_type.png)

### Geographic Market Segmentation

![Room Type vs Borough](visualizations/17_mosaic_room_type_borough.png)

### Final Regression Model Diagnostics

![Regression Diagnostics](visualizations/22_mrm_log_filtered_diagnostics.png)


## Business Recommendations

- Benchmark prices against comparable listings within the same room type and borough.
- Use median and filtered pricing benchmarks to reduce the influence of extreme outliers.
- Consider property capacity, including bedrooms and beds, when evaluating competitive prices.
- Incorporate guest ratings into pricing assessments.
- Account for geographic market segmentation rather than relying on citywide averages.

## Repository Structure

    nyc-airbnb-pricing-analysis/
    ├── data/
    ├── scripts/
    ├── report/
    ├── presentation/
    ├── results/
    ├── visualizations/
    └── README.md

## Project Deliverables

- [R Statistical Analysis Code](scripts/)
- [Dataset](data/)
- [Final Project Report](report/)
- [Project Presentation](presentation/)
- [Statistical Analysis Results](results/)
- [Data Visualizations](visualizations/)

## How to Run the Project

1. Download or clone this repository.
2. Open the R script in RStudio.
3. Install the required packages:

       install.packages(c("readxl", "tidyverse", "car"))

4. Run the R script.
5. Select the Excel dataset when prompted.
6. The original script generates visualizations and statistical results in the MSBA205_Airbnb_Output folder on the user's Desktop.

## Limitations

- Cross-sectional observational data cannot establish causality.
- Missing values reduced the regression sample size.
- Extreme price outliers affected raw-price models.
- Some regression assumption violations remained after transformation.
- Amenities, seasonality, host status, and other potentially relevant variables were not included.
- Findings are specific to the NYC 2024 listing dataset.

## Individual Contribution

Independently completed the data preparation, exploratory analysis, statistical programming, hypothesis testing, regression modeling, visualization development, interpretation of findings, and business recommendations.

## Author

**Anagha Kuzikktil**

Master of Science in Business Analytics

California State University, Sacramento

Completed: May 2026

Originally submitted as an MSBA 205 academic group project.

## Conclusion

This project demonstrates the application of statistical business analytics to a real-world pricing problem, translating complex statistical results into actionable market insights and evidence-based pricing recommendations.
