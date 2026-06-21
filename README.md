# CPC351 - Principles of Data Analytics (Group Project)

<p align="center">
  <img src="https://img.shields.io/badge/Language-Python%20(ML)-3776AB?style=for-the-badge&logo=python&logoColor=white" alt="Language" />
  <img src="https://img.shields.io/badge/Course-CPC351-24292e?style=for-the-badge" alt="Course" />
  <a href="https://github.com/ahmedtags">
    <img src="https://img.shields.io/badge/Profile-ahmedtags-D9A34A?style=for-the-badge&logo=github&logoColor=white" alt="Profile" />
  </a>
  <a href="https://blxman-37fy.vercel.app/">
    <img src="https://img.shields.io/badge/Portfolio-blxman--37fy-0A66C2?style=for-the-badge&logo=googlechrome&logoColor=white" alt="Portfolio" />
  </a>
</p>

---

This repository contains the R programming implementation for the **CPC351: Principles of Data Analytics - Group Project** (Semester 1, Academic Session 2025/2026) at Universiti Sains Malaysia (USM).

## Course Details
- **Course Code:** CPC351 / CPT351
- **Course Name:** Principles of Data Analytics
- **Semester:** Semester 1, Year 3 (2025/2026)

---

## Project Overview

The project is structured into two parts:

### Part 1: Dataset and Conceptual Analysis
- Conceptual analysis of datasets to determine suitable data analytics techniques and models.
- Formulation of problem statements for predictive modeling, clustering, and association rule mining.

### Part 2: Exploratory Data Analysis & Modeling
- **Dataset Selection:** Selected real estate data to analyze price trends and valuation patterns.
- **Data Preparation:** Handled exploratory data analysis, data pre-processing (converting data types, handling missing values, and feature selection).
- **Modeling:** 
  - **Exploratory Data Analysis:** Conducted in [`real_estate_eda.R`](real_estate_eda.R) to understand variables and distributions.
  - **K-Means Clustering:** Implemented in [`k-means_r_analysis_1.r`](k-means_r_analysis_1.r) to segment properties based on attributes such as size, age, and location, providing insights into pricing tiers.

---

## What I Did
- Wrote [`real_estate_eda.R`](real_estate_eda.R) for data preprocessing, outlier detection, and correlation analysis.
- Wrote [`k-means_r_analysis_1.r`](k-means_r_analysis_1.r) to apply K-Means clustering, find the optimal number of clusters (elbow method), and visualize cluster distributions.
- Compiled the complete design, process, and findings in the final project report: [`CPC351_PROJECT_REPORT_FINAL.pdf`](CPC351_PROJECT_REPORT_FINAL.pdf).

---

## Tools & Tech Stack
- **Language:** R
- **IDE:** RStudio
- **Core Algorithms:** K-Means Clustering, Exploratory Data Analysis (EDA)

---

## How to Run

1. Make sure R/RStudio is installed.
2. Place the real estate dataset in the project directory.
3. Open [`real_estate_eda.R`](real_estate_eda.R) to perform the initial pre-processing.
4. Run [`k-means_r_analysis_1.r`](k-means_r_analysis_1.r) to perform the property segmentation analysis and view the resulting cluster groupings.

---

## 📸 Sample Output

### 1. Multiple Linear Regression Model (Real Estate Price Prediction)
- **Train Multiple R-Squared:** `0.9775` (97.75% of price variation explained)
- **Train Adjusted R-Squared:** `0.9768`
- **Test Set R-Squared:** `0.9726`
- **Test Set Adjusted R-Squared:** `0.9705`
- **Mean Absolute Percentage Error (MAPE):** `3.2%`
- **Mean Absolute Error (MAE):** `$16,785`
- **F-statistic:** `1398` (p-value < 0.05, highly significant)

#### Estimated Feature Contributions (Coefficients):
- **Bedrooms (increment of 1):** `+$50,649`
- **Pool (add-on):** `+$47,113`
- **Garden (add-on):** `+$31,368`
- **Bathrooms (increment of 1):** `+$29,880`
- **Floors (increment of 1):** `+$22,172`
- **Garage Size (increment of 1):** `+$1,196`
- **Year Built (increment of 1 year):** `+$1,535`
- **Location Score (increment of 1 score point):** `+$4,674`
- **Distance to Center (increment of 1 unit):** `-$1,874`

---

### 2. K-Means Clustering Model (Learner Engagement Profiling)
- **Optimal Cluster Count (K):** `3` (Determined by Elbow method & Silhouette analysis)
- **Average Silhouette Width:** `0.15` (sample size n=10,000)

#### Developed Personas & Characteristics:
1. **Exam-Focused (Skippers):**
   - High quiz scores and assessments but extremely low video consumption.
   - Low overall course completion rate due to platform compliance rules.
2. **Minimalist Bingers (Gamers):**
   - Highest video completion rates but extremely low time spent.
   - Fast-forward/click-through behavior faking progress to gamify the platform metrics.
3. **Model Students (High Engagement):**
   - Maximum engagement across all tracked parameters (time spent, quiz scores, discussions).
   - High overall course completion rates.
