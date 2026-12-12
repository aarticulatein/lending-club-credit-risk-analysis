# Data

The raw LendingClub dataset is not included in this repository because of its large file size.

## Source

LendingClub accepted loans, 2007–2018 Q4, published on Kaggle:

https://www.kaggle.com/datasets/wordsforthewise/lending-club

**File used:** `accepted_2007_to_2018Q4.csv.gz`

## Project Dataset

The raw file contains approximately 2.26M accepted loan records. This project uses roughly 1.35M loans with a final outcome (Fully Paid, Charged Off or Default). Loans still Current or Late are excluded because their outcome is unknown.

- **Target:** `is_default` = 1 for Charged Off or Default, 0 for Fully Paid.
- **Borrower and loan variables:** Loan amount, term, income, DTI, FICO score (midpoint of low and high), revolving utilisation, credit history length, employment length, home ownership, verification status and loan purpose.
- **Outcome fields:** Total payments, principal repaid and recoveries are used for performance measurement only, never as model features. Cash surplus and unrepaid principal are calculated from these fields.
- **Cleaning:** Records missing critical loan information are removed; implausible DTI and income values are set to missing; annual income is capped at the 99.5th percentile.
- **Modelling split:** Training data: 2009–2014 loans. Test data: 2015 loans.

## Reproducibility

1. Download `accepted_2007_to_2018Q4.csv.gz` from the Kaggle link above.
2. Place the downloaded file in this `data/` folder.
3. Run the notebook through Section 3 to clean the data and export `loans_pg.csv`.
