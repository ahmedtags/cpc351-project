# CPC351 - Principles of Data Analytics (Group Project)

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
