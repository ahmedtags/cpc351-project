# ==========================================
# PART 0: LIBRARIES
# ==========================================
# install.packages(c("dplyr", "ggplot2", "cluster", "reshape", "tidyr"))
library(dplyr)
library(ggplot2)
library(cluster)
library(reshape2)
library(tidyr)

# ==========================================
# PART 1: DATA LOADING
# ==========================================
df <- read.csv("Course_Completion_Dataset.csv", stringsAsFactors = FALSE)
cat("Original Data Size:", dim(df), "\n")

# ==========================================
# PART 2: DATA CLEANING
# ==========================================

# 1. Remove Duplicates
initial_count <- nrow(df)
df <- df %>% distinct() # distinct() from dplyr removes duplicate rows
if(nrow(df) < initial_count) {
  cat("Removed", initial_count - nrow(df), "duplicate rows.\n")
} else {
  cat("No duplicates found.\n")
}

# 2. Handle Missing Values
missing_values <- sum(is.na(df))
if(missing_values > 0) {
  cat("Found", missing_values, "missing values. Dropping rows...\n")
  df <- na.omit(df)
} else {
  cat("No missing values found.\n")
}

# 3. Drop unnecessary columns
cols_to_drop <- c("Student_ID", "Name", "Enrollment_Date", "Course_ID")
df <- df[, !(names(df) %in% cols_to_drop)]

cat("Cleaned Data Size:", dim(df), "\n")

# ==========================================
# PART 3a: FEATURE SELECTION & CORRELATION ANALYSIS
# ==========================================

# Select ONLY behavioral metrics
behavioral_cols <- c(
  "Time_Spent_Hours", 
  "Quiz_Score_Avg", 
  "Login_Frequency", 
  "Video_Completion_Rate", 
  "Discussion_Participation", 
  "Days_Since_Last_Login", 
  "Assignments_Submitted"
)

df_features <- df[, behavioral_cols]

# ==========================================
# 3a VISUALISATION 1: CORRELATION CHECK
# ==========================================
# Checking if variables are too similar

cor_matrix <- cor(df_features)
melted_cor <- melt(cor_matrix)

p_corr <- ggplot(data = melted_cor, aes(x=Var1, y=Var2, fill=value)) + 
  geom_tile() +
  scale_fill_gradient2(low = "blue", high = "red", mid = "white", 
                       midpoint = 0, limit = c(-1,1)) +
  geom_text(aes(label = round(value, 2)), color = "black", size = 3) +
  theme_minimal() + 
  theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
  labs(title = "Feature Correlation Matrix", x = "", y = "")

print(p_corr)

# ==========================================
# 3a VISUALISATION 2: OUTLIER DETECTION
# ==========================================
# Check for extreme values that might distort K-Means centroids

# Reshape data to tall format for plotting
df_long <- df_features %>% 
  pivot_longer(cols = everything(), names_to = "Metric", values_to = "Value")

p_box <- ggplot(df_long, aes(x = Metric, y = Value, fill = Metric)) +
  geom_boxplot(alpha = 0.7, outlier.colour = "red", outlier.shape = 8) +
  facet_wrap(~Metric, scales = "free") +
  theme_minimal() +
  theme(axis.text.x = element_blank(), legend.position = "none") +
  labs(title = "Distribution & Outliers of Behavioral Metrics", x = "")

print(p_box)

# ==========================================
# PART 3b: SCALING
# ==========================================

# Normalize (Min-Max Scaling)
# Custom function to mimic MinMaxScaler
normalize <- function(x) {
  return ((x - min(x)) / (max(x) - min(x)))
}

# Apply normalization to the behavioral columns
df_scaled <- as.data.frame(lapply(df_features, normalize))

# ==========================================
# PART 4: MODELING (K-MEANS)
# ==========================================

# 1. Determine Optimal K (Elbow Method)
cat("Calculating optimal K (Elbow Method)...\n")
wss <- numeric(10) # Vector to store Within-Cluster Sum of Squares

set.seed(42) # Ensure reproducibility
for (k in 1:10) {
  # nstart=10 is equivalent to n_init=10 in Python
  kmeans_model <- kmeans(df_scaled, centers = k, nstart = 10)
  wss[k] <- kmeans_model$tot.withinss
}

# 2. Plot the Elbow Curve using base R plotting or ggplot
elbow_df <- data.frame(k = 1:10, wss = wss)

p1 <- ggplot(elbow_df, aes(x = k, y = wss)) +
  geom_line(color = "blue", linetype = "dashed") +
  geom_point(color = "blue", size = 2) +
  ggtitle('Elbow Method') +
  xlab('Number of Clusters (k)') +
  ylab('Total Within-Cluster Sum of Squares') +
  theme_minimal()

print(p1)

# 3. Run the Final K-Means Model (k=3)
cat("Running Final K-Means (k=3)...\n")
set.seed(42)
kmeans_final <- kmeans(df_scaled, centers = 3, nstart = 10)

# ==========================================
# VALIDATION METRIC: SILHOUETTE ANALYSIS
# ==========================================
# Measures how similar a student is to their own cluster vs. other clusters.

# Full dataset (100k rows) is too large. We used a statistically significant sample (n=10,000) to estimate the score.

set.seed(42) # Ensure result is the same every time
sample_indices <- sample(1:nrow(df_scaled), 10000) # Pick 10,000 random students

# Create subsets for the sample
sample_data <- df_scaled[sample_indices, ]
sample_clusters <- kmeans_final$cluster[sample_indices]

# Calculate Silhouette Information on the SAMPLE
sil <- silhouette(sample_clusters, dist(sample_data))

# Calculate average silhouette width
avg_sil_width <- mean(sil[, 3])
cat("Average Silhouette Width (Sampled):", round(avg_sil_width, 2), "\n")

# Visualization: Silhouette Plot
palette <- colorRampPalette(c("purple", "red", "yellow"))(3)

plot(sil, border = NA, col = palette[as.factor(sil[, 1])], 
     main = "Silhouette Plot (Sampled n=10,000)",
     xlab = "Silhouette Width (Cluster Cohesion)",
     do.n.k = FALSE, do.clus.stat = FALSE)

abline(v = mean(sil[, 3]), lty = 2, col = "red")




clusters <- kmeans_final$cluster



# ==========================================
# PART 5: ANALYSIS & LABELLING
# ==========================================

# Attach clusters to the main dataframe
df$Cluster <- clusters

# Labeling Logic
# Calculate means for key variables by Cluster
means <- df %>% 
  group_by(Cluster) %>% 
  summarise(
    Video_Completion_Rate = mean(Video_Completion_Rate),
    Quiz_Score_Avg = mean(Quiz_Score_Avg),
    Time_Spent_Hours = mean(Time_Spent_Hours)
  )

# Logic to identify personas
# Convert to simple vectors for finding min/max indices
# Note: R indices start at 1, but cluster labels might be arbitrary. 
# We match the specific Cluster ID from the means dataframe.

id_exam <- means$Cluster[which.min(means$Video_Completion_Rate)] # Lowest Video
id_model <- means$Cluster[which.max(means$Time_Spent_Hours)]     # Highest Time

# The remaining one is the Binger
all_ids <- unique(means$Cluster)
id_binger <- setdiff(all_ids, c(id_exam, id_model))

# Apply the labels
df$Persona <- case_when(
  df$Cluster == id_exam ~ "Exam-Focused (Skippers)",
  df$Cluster == id_model ~ "Model Students (High Engagement)",
  df$Cluster == id_binger ~ "Minimalist Bingers (Gamers)"
)

# Calculate Outcome Stats
# Create Binary Completed column (1/0)
df$Completed_Binary <- ifelse(df$Completed == "Completed", 1, 0)

# Generate Profile Table
profile <- df %>%
  group_by(Persona) %>%
  summarise(across(c(all_of(behavioral_cols), "Completed_Binary"), mean))

print("Final Persona Profiles:")
print(profile)

# ==========================================
# PART 6: VISUALIZATION
# ==========================================

# PCA for 2D Projection
pca_res <- prcomp(df_scaled, center = TRUE, scale. = FALSE) # Already scaled
df$PC1 <- pca_res$x[, 1]
df$PC2 <- pca_res$x[, 2]

# Plot 1: Cluster Map (PCA)
p2 <- ggplot(df, aes(x = PC1, y = PC2, color = Persona)) +
  geom_point(alpha = 0.6) +
  scale_color_viridis_d() +
  ggtitle('Cluster Map (PCA)') +
  theme_minimal()

# Plot 2: Video vs Quiz comparison
p3 <- ggplot(df, aes(x = Video_Completion_Rate, y = Quiz_Score_Avg, color = Persona)) +
  geom_point(alpha = 0.5) +
  scale_color_viridis_d() +
  ggtitle('The Efficiency Paradox: Video vs Quiz') +
  theme_minimal() +
  theme(legend.position = "right")

# Display plots
print(p2)
print(p3)

cat("Analysis Complete.")