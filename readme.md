# Laptop Data Cleaning and Exploratory Data Analysis using SQL

## 📌 Project Overview

This project demonstrates **data cleaning and exploratory data analysis (EDA)** on a laptop dataset using SQL.
The objective was to transform raw, inconsistent data into a structured dataset and extract insights about laptop pricing, hardware specifications, and brand distribution.

The project covers the complete workflow:

* Data Cleaning
* Feature Engineering
* Exploratory Data Analysis

---

## 🗂 Dataset

The dataset contains information about different laptop models including:

* Company
* Laptop Type
* Screen Size
* CPU
* GPU
* RAM
* Storage
* Operating System
* Weight
* Price

---

## 🧹 Data Cleaning

The raw dataset contained inconsistent formats and required cleaning before analysis.

Cleaning steps performed:

* Removed duplicate rows
* Renamed incorrect column names
* Converted columns to proper data types
* Removed units from numeric fields (GB, kg)
* Handled missing values
* Standardized operating system categories
* Extracted CPU and GPU features
* Parsed screen resolution into width and height
* Extracted storage types and capacities

---

## ⚙ Feature Engineering

Additional columns were created to improve analysis:

* `cpu_brand`
* `cpu_speed`
* `gpu_brand`
* `memory_type`
* `primary_storage`
* `secondary_storage`
* `resolution_width`
* `resolution_height`
* `touchscreen`

These features enabled deeper analysis of laptop specifications and price relationships.

---

## 📊 Exploratory Data Analysis (EDA)

EDA was performed to understand patterns in the dataset.

Analysis included:

* Dataset overview and structure
* Price distribution statistics
* Quartile analysis (Q1, Median, Q3)
* Laptop distribution by company
* RAM distribution
* Laptop type distribution
* Price comparison across hardware specifications

---

## 📈 Key Insights

Some important insights from the analysis:

* Laptops with **higher RAM configurations tend to have higher prices**.
* **Apple and gaming laptop brands** generally have higher average prices.
* **SSD-based storage laptops are more expensive** compared to HDD-based models.
* Premium laptop types such as **gaming and ultrabooks** show higher price ranges.

---

## 🛠 Tools Used

* SQL
* MySQL
* VS Code
* GitHub

---

## 📂 Project Structure

```
Laptop_dataset_cleaning_EDA
│
├── laptopData.csv
├── data_cleaning.sql
├── analysis_queries.sql
└── README.md
```

---

## 🚀 Future Improvements

Future work could include:

* Data visualization using Python or Power BI
* Building price prediction models
* Deeper hardware performance analysis

---

## 👤 Author

Mohd Mufeed
BTech Information Technology
Aspiring Data Analyst
