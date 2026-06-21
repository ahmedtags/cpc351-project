# =============================================================================
# CPC351 Data Analytics Project
# Part 2(2a): Exploratory Data Analysis and Data Cleaning
# Dataset: Real Estate Dataset
# Analytical Model: Multiple Linear Regression
# =============================================================================

# Load required libraries
library(tidyverse)
library(corrplot)
library(ggplot2)
library(gridExtra)
library(caret)

# =============================================================================
# 1. DATA LOADING
# =============================================================================

df <- read.csv("real_estate_dataset.csv", stringsAsFactors = FALSE)
cat("Original Data Size:", dim(df), "\n")

# View first few rows
cat("First 6 rows:\n")
head(df)

# =============================================================================
# 2. DATA STRUCTURE AND TYPES
# =============================================================================
cat("\n=== DATA STRUCTURE ===\n")
str(df)

cat("\n=== COLUMN NAMES ===\n")
print(names(df))

# =============================================================================
# 3. MISSING VALUES AND DUPLICATE ANALYSIS
# =============================================================================

cat("\n=== MISSING VALUES ANALYSIS ===\n")
missing_counts <- colSums(is.na(df))
print(missing_counts)

cat("\nTotal missing values:", sum(missing_counts), "\n")

cat("\n=== DUPLICATE RECORDS ANALYSIS ===\n")

# Count exact duplicate rows
duplicate_count <- sum(duplicated(df))
cat("Total duplicate rows found:", duplicate_count, "\n")

cat("No missing values or duplicates were found.\n")

# =============================================================================
# 4. DATA TYPE VERIFICATION AND CONVERSION
# =============================================================================

# Check current types
print(sapply(df, class))

# Convert binary variables to factors for better interpretation
df$Has_Garden <- factor(df$Has_Garden, levels = c(0, 1), labels = c("No", "Yes"))
df$Has_Pool <- factor(df$Has_Pool, levels = c(0, 1), labels = c("No", "Yes"))

cat("\nBinary variables converted to factors: Has_Garden, Has_Pool\n")

# =============================================================================
# 5. OUTLIER DETECTION
# =============================================================================

detect_outliers <- function(x, col_name) {
  Q1 <- quantile(x, 0.25, na.rm = TRUE)
  Q3 <- quantile(x, 0.75, na.rm = TRUE)
  IQR <- Q3 - Q1
  lower_bound <- Q1 - 1.5 * IQR
  upper_bound <- Q3 + 1.5 * IQR
  outliers <- sum(x < lower_bound | x > upper_bound)
  cat(sprintf("%s: %d outliers (%.1f%%)\n", col_name, outliers, 100*outliers/length(x)))
  return(outliers)
}

# Check outliers for continuous variables
continuous_vars <- c("Square_Feet", "Year_Built", "Garage_Size", 
                     "Location_Score", "Distance_to_Center", "Price")
for (var in continuous_vars) {
  detect_outliers(df[[var]], var)
}

cat("\nNote: Outliers are within reasonable ranges for real estate data.\n")
cat("Decision: Retain all observations as they represent valid property variations.\n")

# =============================================================================
# 6. CLEAN DATASET PREPARATION
# =============================================================================

# Create clean dataset for MLR (keeping numeric versions for regression)
df_clean <- read.csv("real_estate_dataset.csv") %>%
  select(-ID)  # Remove ID as it's not a predictor and carries no semantic meaning

# Save clean dataset
write.csv(df_clean, "real_estate_clean.csv", row.names = FALSE)
cat("\nClean dataset saved: real_estate_clean.csv\n")

cat("\n=== DATA PREPARATION COMPLETE ===\n")

# =============================================================================
# 7. DATA ANALYSIS
# =============================================================================

# Distribution of Target Variable (Price)
ggplot(df_clean, aes(x = Price)) +
  geom_histogram(bins = 30, fill = "steelblue", color = "white", alpha = 0.7) +
  labs(title = "Distribution of Property Prices",
       x = "Price ($)", y = "Frequency") +
  theme_minimal() +
  scale_x_continuous(labels = scales::comma)

# Correlation Matrix
correlation_matrix <- cor(df_clean)

# Data correlation with Price (sorted)
cat("\n=== CORRELATION WITH PRICE ===\n")
price_corr <- sort(correlation_matrix["Price", ], decreasing = TRUE)
print(round(price_corr, 3))

rb_colors <- colorRampPalette(c("red", "white", "blue"))(200)
corrplot(correlation_matrix, method = "color", type = "upper",
         col = rb_colors,
         addCoef.col = "black", number.cex = 0.85,
         tl.col = "black", tl.srt = 45,
         title = "Correlation Matrix - Real Estate Features",
         mar = c(0, 0, 2, 0))

cat("\nKey Finding from the Property Prices Distributions Plot:\n")
cat("- Target Variable (Price): Approximately normally distributed\n")
cat("\nKey Findings from Correlation Analysis:\n")
cat("- Num_Bedrooms has strongest correlation with Price (r = 0.564)\n")
cat("- Square_Feet shows strong positive correlation (r = 0.559)\n")
cat("- Year_Built moderately correlated (r = 0.418)\n")
cat("- Distance_to_Center shows near-zero correlation (r = 0.001)\n")

cat("\n=== DATA ANALYSIS COMPLETE ===\n")
cat("The dataset is ready for Multiple Linear Regression analysis.\n")


# =============================================================================
# CPC351 Data Analytics Project
# Part 2(3a, 3b, 3c): Model Planning and Development
# Dataset: Real Estate Dataset
# Analytical Model: Multiple Linear Regression
# =============================================================================

# =============================================================================
# 1. SHAPE OF DATASET
# =============================================================================

# Display shape
cat("Cleaned Real Estate Dataset: ", nrow(df_clean), "properties, ", ncol(df_clean), "features\n")
cat("Target variable: Price\n")
cat("Predictors: ", paste(names(df_clean)[names(df_clean) != "Price"], collapse = ", "), "\n\n")

# =============================================================================
# 2. DATA SPLITTING (70:30 RATIO)
# =============================================================================

set.seed(111) # Ensure reproducibility and ensure same results each time
train_index <- createDataPartition(df_clean$Price, p = 0.70, list = FALSE) # 70:30 split
train_data <- df_clean[train_index, ] # 70% for training set
test_data <- df_clean[-train_index, ] # 30% for test set

cat("Training set: ", nrow(train_data), " properties\n")
cat("Testing set:  ", nrow(test_data), " properties\n")
cat("Training set and Test Set now have the ratio of 70:30. \n\n")

# =============================================================================
# 3. BUILD MULTIPLE LINEAR REGRESSION MODEL
# =============================================================================

# Build model with all predictors/features
mlr_model <- lm(Price ~ ., data = train_data)

# Model summary
cat("\nModel Summary:\n")
print(summary(mlr_model))

# =============================================================================
# 4. PREDICTOR SIGNIFICANCE ANALYSIS
# =============================================================================

model_summary <- summary(mlr_model)

# Extract coefficients
coef_table <- as.data.frame(model_summary$coefficients)
coef_table <- coef_table %>%
  mutate(
    Predictor = rownames(coef_table),
    Significance = case_when(
      `Pr(>|t|)` < 0.001 ~ "***",
      `Pr(>|t|)` < 0.01 ~ "**",
      `Pr(>|t|)` < 0.05 ~ "*",
      TRUE ~ ""
    )
  ) %>%
  select(Predictor, Estimate, `Std. Error`, `t value`, `Pr(>|t|)`, Significance) %>%
  arrange(`Pr(>|t|)`)

# Display significant predictors
significant_preds <- coef_table[coef_table$`Pr(>|t|)` < 0.05, ]
cat("\n============== PREDICTOR SIGNIFICANCE ==============\n")
cat("\nStatistically Significant Predictors (p < 0.05):\n")
print(significant_preds, row.names = FALSE, digits = 4)

# =============================================================================
# 5. PREDICTION ON TEST SET
# =============================================================================

# Make predictions
predictions <- predict(mlr_model, newdata = test_data)

# Calculate performance metrics
actual <- test_data$Price
predicted <- predictions

rmse <- sqrt(mean((actual - predicted)^2))
mae <- mean(abs(actual - predicted))
mape <- mean(abs((actual - predicted) / actual)) * 100
r2_test <- cor(actual, predicted)^2
n <- nrow(test_data)
k <- 10
adj_r2_test <- 1 - ((1 - r2_test) * (n - 1) / (n - k - 1))

cat("\n================ PREDICTION ACCURACY ================\n")
cat(sprintf("RMSE: $%.0f\n", rmse))
cat(sprintf("MAE:  $%.0f\n", mae))
cat(sprintf("MAPE:  %.1f%%\n", mape))
cat(sprintf("R² on test: %.4f\n", r2_test))
cat(sprintf("Adjusted R² on test: %.4f\n", adj_r2_test))

# =============================================================================
# 6. VISUALIZATIONS
# =============================================================================

cat("\n================= VISUALIZATIONS =================\n")

# Plot 1: Actual vs Predicted Prices
ggplot(data.frame(Actual = actual, Predicted = predicted), 
             aes(x = Actual, y = Predicted)) +
  geom_point(alpha = 0.6, color = "blue") +
  geom_abline(intercept = 0, slope = 1, color = "red", linetype = "dashed") +
  labs(title = "Actual vs Predicted Prices",
       x = "Actual Price ($)", y = "Predicted Price ($)") +
  theme_minimal() +
  scale_x_continuous(labels = scales::comma) +
  scale_y_continuous(labels = scales::comma)

# Plot 2: Residuals Distribution
residuals <- actual - predicted
ggplot(data.frame(Residuals = residuals), aes(x = Residuals)) +
  geom_histogram(bins = 30, fill = "steelblue", alpha = 0.7) +
  labs(title = "Residuals Distribution",
       x = "Residuals ($)", y = "Frequency") +
  theme_minimal()

# =============================================================================
# 7. KEY FINDINGS
# =============================================================================

cat("=================== KEY FINDINGS ===================\n")
cat(sprintf("\n1. Model explains %.1f%% of price variation\n", model_summary$adj.r.squared * 100))
cat(sprintf("2. %d out of %d predictors are significant\n", 
            nrow(significant_preds) - 1, nrow(coef_table) - 1))
cat(sprintf("3. Average prediction error: $%.0f (RMSE)\n", rmse))
cat(sprintf("4. Average percentage error: %.1f%%\n", mape))

# Save model
saveRDS(mlr_model, "mlr_model.rds")
cat("\nModel saved: mlr_model.rds\n")