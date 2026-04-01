# Hotel Booking Cancellation Prediction (R Preprocessing + Python Modeling)

## Project Overview

This project predicts whether a hotel booking will be cancelled using a complete machine learning pipeline that combines:

1. **Data preprocessing in R**
2. **Modeling in Python**

The raw dataset is first cleaned and transformed using R.
The processed datasets are then used in Python to train and evaluate machine learning models.

In this project:

* **Logistic Regression** is used as the **baseline model**
* **Gradient Boosting** is used as the **main model**

This repository demonstrates a real-world data science workflow across multiple tools.

---

## Dataset

### Raw Dataset

* `data/raw/hotel_bookings.csv`

### Processed Datasets (generated in R)

* `data/processed/hotel_preprocessed_full.csv`
* `data/processed/hotel_train.csv`
* `data/processed/hotel_test.csv`
* `data/processed/hotel_val.csv`

### Target Variable

* `is_canceled`

  * `1` → Booking cancelled
  * `0` → Booking not cancelled

### Dataset Description

The dataset contains hotel booking information such as:

* lead time
* arrival date details
* number of adults, children, and babies
* meal type
* country
* market segment
* deposit type
* previous cancellations
* customer type
* average daily rate (ADR)

---

## Workflow

### 1. Data Preprocessing in R

File:
`r_preprocessing/scripts/hotel_preprocessing.R`

Steps performed:

* data cleaning
* handling missing values
* feature engineering
* dataset splitting into train, validation, and test sets
* saving processed datasets

---

### 2. Modeling in Python

File:
`python_modeling/notebooks/Gradient_Boosting.ipynb`

Steps performed:

* loading processed datasets
* baseline model: Logistic Regression
* main model: Gradient Boosting
* model evaluation and comparison

---

## Machine Learning Models

### Baseline Model

* Logistic Regression

### Main Model

* Gradient Boosting Classifier

---

## Evaluation Metrics

(These are computed inside the notebook)

* Accuracy
* Precision
* Recall
* F1-score
* ROC-AUC

---

## Project Structure

```text
hotel-booking-cancellation-r-preprocessing/
├── data/
│   ├── raw/
│   │   └── hotel_bookings.csv
│   └── processed/
│       ├── hotel_preprocessed_full.csv
│       ├── hotel_train.csv
│       ├── hotel_test.csv
│       └── hotel_val.csv
├── r_preprocessing/
│   └── scripts/
│       └── hotel_preprocessing.R
├── python_modeling/
│   ├── notebooks/
│   │   └── Gradient_Boosting.ipynb
│   └── src/
├── requirements.txt
├── .gitignore
└── README.md
```

---

## Technologies Used

### R

* R
* (Add packages you used, e.g., dplyr, tidyverse, readr)

### Python

* Python
* pandas
* numpy
* scikit-learn
* matplotlib
* seaborn
* jupyter

---

## How to Run the Project

### Step 1: Run R preprocessing

1. Place dataset in:

   ```text
   data/raw/hotel_bookings.csv
   ```

2. Open and run:

   ```text
   r_preprocessing/scripts/hotel_preprocessing.R
   ```

3. Ensure outputs are created in:

   ```text
   data/processed/
   ```

---

### Step 2: Run Python modeling

1. Create virtual environment

Windows:

```bash
python -m venv .venv
.venv\Scripts\activate
```

Mac/Linux:

```bash
python3 -m venv .venv
source .venv/bin/activate
```

2. Install dependencies

```bash
pip install -r requirements.txt
```

3. Open and run notebook:

```text
python_modeling/notebooks/Gradient_Boosting.ipynb
```

---

## Notes

* The project separates preprocessing (R) and modeling (Python) for clarity.
* All results and outputs are contained inside the Jupyter Notebook.
* No original code was modified; only repository structure and documentation were added.

---

## Author

Machine Learning Project for academic and portfolio purposes.
