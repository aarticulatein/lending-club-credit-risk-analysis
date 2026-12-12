## Project Dataset

The raw file contains approximately 2.26M accepted loan records. This project uses the roughly 1.35M loans with a final outcome (Fully Paid, Charged Off or Default); loans still current or late are excluded because their outcome is unknown.

- **Target:** `is_default` = 1 for Charged Off or Default, 0 for Fully Paid.
- **Borrower and loan variables:** loan amount, term, income, DTI, FICO score (midpoint of low and high), revolving utilisation, credit history length, employment length, home ownership, verification status and loan purpose.
- **Outcome fields (used for measurement only, never as model features):** total payments, principal repaid, recoveries, from which cash surplus and unrepaid principal are calculated.
- **Cleaning:** records missing critical loan information removed; implausible DTI and income values set to missing; annual income capped at the 99.5th percentile.
- **Modelling split:** trained on 2009-2014 loans, tested on 2015 loans.
