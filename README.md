# LendingClub Credit Risk Analysis

End-to-end credit risk analysis of approximately 1.35M cleaned LendingClub loan records (2007–2018) using Python, PostgreSQL and machine learning to identify portfolio losses and recommend improvements to lending policy.

## Business question

Where is the portfolio losing money, and what should leadership change?

## Key findings

- **Portfolio:** 1.35M cleaned loan records ($19.4B funded): approximately 20% default rate, 2.86% cash return and $3.0B in unrepaid principal.
- **Pricing does not cover risk:** 7 of 14 grade-term combinations generated negative cash surplus (Grade D at 60 months; Grades E, F and G at both terms): 210,798 loans, $3.96B funded and -$64M cash surplus.
- **Term matters:** Interest rates are almost identical across terms within a grade, yet 60-month loans have default rates 3.7 to 9.5 percentage points higher.
- **Quality declined while pricing stayed flat:** Default rates rose from 15.6% (2013 loans) to 23.3% (2016 loans), while average interest rates remained around 13–14%.
- **Borrower risk:** For 60-month loans, every DTI 30%+ segment generated negative cash returns. The worst segment (FICO below 680) had a 52% default rate and -11.65% cash return.
- **Model:** Borrower-only features ranked default risk with ROC-AUC 0.70 and KS 0.29; term and FICO were among the strongest predictors. In the 36-month-only analysis, rejecting the riskiest 20% reduced the bad rate from 14.89% to 12.48% and increased cash return from 6.55% to 7.03%, but total cash surplus fell from $237.43M to $209.74M.

## Visualisations

![Cash return by grade and term](images/01_cash_return_grade_term.png)

![Default rate vs interest rate](images/02_default_vs_rate.png)

![Loan performance by vintage](images/03_vintage_trend.png)

![Cash return by borrower risk segment](images/04_segment_heatmap.png)

## Recommendations

1. **Stop originating or reprice** Grade D at 60 months and Grades E to G, which historically generated negative cash surplus.
2. **Price loan terms separately:** Add a term premium or amount cap for 60-month loans in Grade C and below.
3. **Tighten underwriting** for DTI above 30%, and for FICO below 680 with DTI above 20%. Use risk scores to set a cutoff that balances returns against lending volume, and monitor defaults by vintage.

## Approach

1. **Python:** Data cleaning, validation and feature engineering.
2. **PostgreSQL:** Database setup, data validation, analytical views and queries for grade, term, vintage and borrower-segment performance.
3. **Python:** Visualisation, Logistic Regression and Random Forest with a time-based split (training: 2009–2014; testing: 2015).

Post-origination fields (payments and recoveries) were used to measure outcomes only, never as model features, to avoid target leakage.

## Repository structure

```text
├── notebooks/
│   └── Lending_Club_Credit_Risk_Analysis.ipynb
├── SQL/
│   ├── 01_database_setup_and_validation.sql
│   ├── 02_portfolio_analysis.sql
│   ├── 03_analysis_views_and_queries.sql
│   ├── 04_analysis_validation.sql
│   └── 05_advanced_sql.sql
├── images/
│   └── charts used in this README
├── data/
│   └── README.md (raw dataset excluded)
├── .gitignore
├── README.md
└── requirements.txt
```

## How to reproduce

1. Download `accepted_2007_to_2018Q4.csv.gz` from the Kaggle source referenced in `data/README.md` and place it in `data/`.
2. Install the required Python dependencies:

   ```bash
   pip install -r requirements.txt
   ```

3. Run the notebook through Section 3; it exports `loans_pg.csv`.
4. In PostgreSQL, run `SQL/01_database_setup_and_validation.sql`, load the CSV using `\copy`, then run SQL scripts 02–05.
5. Run the remaining notebook sections for SQL analysis, visualisations and modelling.

## Limitations

- Accepted loans only; rejected applicants are not included.
- Cash surplus is not net profit; it excludes funding costs and the timing of recoveries.
- 2015–2018 vintages are not fully matured, which may understate observed defaults and affect return comparisons.
- Model scores rank risk and are not calibrated probabilities.
- The annual income cap was calculated before the train-test split, introducing potential preprocessing leakage.
- Results are historical and observational and do not establish causality.

## Tools

Python (pandas, NumPy, scikit-learn, matplotlib), PostgreSQL, SQLAlchemy and Jupyter Notebook.

## Author

Aarti Sharma | [LinkedIn](https://www.linkedin.com/in/aarti-sharma-9407731b6/)
