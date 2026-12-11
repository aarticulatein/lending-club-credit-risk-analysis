
-- LENDING CLUB CREDIT RISK ANALYSIS
-- 05. ADVANCED SQL ANALYSIS
--
-- Objective:
-- Identify high-risk borrower segments and understand
-- how default risk and unrepaid principal are distributed.
--
-- Note:
-- This analysis uses historical resolved loans.
-- Cash surplus is not net profit.
-- Unrepaid principal does not deduct recoveries.


-- 1. RANK BORROWER SEGMENTS BY DEFAULT RISK

WITH segment_risk AS (
    SELECT
        CASE
            WHEN dti < 10 THEN 'DTI <10'
            WHEN dti < 20 THEN 'DTI 10-20'
            WHEN dti < 30 THEN 'DTI 20-30'
            ELSE 'DTI 30+'
        END AS dti_band,

        CASE
            WHEN fico IS NULL THEN 'FICO Missing'
            WHEN fico < 680 THEN 'FICO <680'
            WHEN fico < 720 THEN 'FICO 680-719'
            WHEN fico < 760 THEN 'FICO 720-759'
            ELSE 'FICO 760+'
        END AS fico_band,

        term_months,
        COUNT(*) AS total_loans,
        SUM(is_default) AS defaulted_loans,

        ROUND(
            AVG(is_default)::numeric * 100, 2
        ) AS default_rate_pct,

        ROUND(SUM(funded_amnt), 2) AS funded_amount,
        ROUND(SUM(unrepaid_principal), 2) AS unrepaid_principal

    FROM public.loans
    WHERE dti IS NOT NULL
    GROUP BY 1, 2, 3
    HAVING COUNT(*) >= 500
)

SELECT
    dti_band,
    fico_band,
    term_months,
    total_loans,
    defaulted_loans,
    default_rate_pct,
    funded_amount,
    unrepaid_principal,

    RANK() OVER (
        ORDER BY default_rate_pct DESC
    ) AS risk_rank

FROM segment_risk
ORDER BY risk_rank, total_loans DESC;


-- 2. IDENTIFY CONCENTRATION OF UNREPAID PRINCIPAL

WITH segment_exposure AS (
    SELECT
        CASE
            WHEN dti < 10 THEN 'DTI <10'
            WHEN dti < 20 THEN 'DTI 10-20'
            WHEN dti < 30 THEN 'DTI 20-30'
            ELSE 'DTI 30+'
        END AS dti_band,

        CASE
            WHEN fico IS NULL THEN 'FICO Missing'
            WHEN fico < 680 THEN 'FICO <680'
            WHEN fico < 720 THEN 'FICO 680-719'
            WHEN fico < 760 THEN 'FICO 720-759'
            ELSE 'FICO 760+'
        END AS fico_band,

        term_months,
        COUNT(*) AS total_loans,
        SUM(unrepaid_principal) AS unrepaid_principal

    FROM public.loans
    WHERE dti IS NOT NULL
    GROUP BY 1, 2, 3
),

exposure_share AS (
    SELECT
        *,
        SUM(unrepaid_principal) OVER () AS total_unrepaid_principal,

        100.0 * unrepaid_principal /
        NULLIF(SUM(unrepaid_principal) OVER (), 0)
        AS exposure_share_pct

    FROM segment_exposure
)

SELECT
    dti_band,
    fico_band,
    term_months,
    total_loans,

    ROUND(unrepaid_principal, 2) AS unrepaid_principal,
    ROUND(exposure_share_pct, 2) AS exposure_share_pct,

    ROUND(
        SUM(exposure_share_pct) OVER (
            ORDER BY unrepaid_principal DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ), 2
    ) AS cumulative_exposure_pct

FROM exposure_share
WHERE unrepaid_principal > 0
ORDER BY unrepaid_principal DESC;


-- 3. IDENTIFY SEGMENTS THAT CONTRIBUTE DISPROPORTIONATELY TO DEFAULTS

WITH segment_defaults AS (
    SELECT
        CASE
            WHEN dti < 10 THEN 'DTI <10'
            WHEN dti < 20 THEN 'DTI 10-20'
            WHEN dti < 30 THEN 'DTI 20-30'
            ELSE 'DTI 30+'
        END AS dti_band,

        CASE
            WHEN fico IS NULL THEN 'FICO Missing'
            WHEN fico < 680 THEN 'FICO <680'
            WHEN fico < 720 THEN 'FICO 680-719'
            WHEN fico < 760 THEN 'FICO 720-759'
            ELSE 'FICO 760+'
        END AS fico_band,

        term_months,
        COUNT(*) AS total_loans,
        SUM(is_default) AS defaulted_loans

    FROM public.loans
    WHERE dti IS NOT NULL
    GROUP BY 1, 2, 3
    HAVING COUNT(*) >= 500
),

segment_contribution AS (
    SELECT
        *,
        100.0 * total_loans /
        NULLIF(SUM(total_loans) OVER (), 0)
        AS loan_share_pct,

        100.0 * defaulted_loans /
        NULLIF(SUM(defaulted_loans) OVER (), 0)
        AS default_share_pct

    FROM segment_defaults
)

SELECT
    dti_band,
    fico_band,
    term_months,
    total_loans,
    defaulted_loans,

    ROUND(
        100.0 * defaulted_loans /
        NULLIF(total_loans, 0), 2
    ) AS default_rate_pct,

    ROUND(loan_share_pct, 2) AS loan_share_pct,
    ROUND(default_share_pct, 2) AS default_share_pct,

    ROUND(
        default_share_pct /
        NULLIF(loan_share_pct, 0), 2
    ) AS default_concentration_index

FROM segment_contribution
ORDER BY default_concentration_index DESC;
