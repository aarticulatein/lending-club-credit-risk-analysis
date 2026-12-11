
-- LENDING CLUB CREDIT RISK ANALYSIS
-- 03. ANALYSIS VIEWS AND QUERIES


-- 1. CREATE ANALYSIS VIEWS

-- View 1: Grade and term analysis

CREATE OR REPLACE VIEW public.v_grade_term AS
SELECT
    grade,
    term_months,
    COUNT(*) AS loans,
    ROUND(AVG(is_default)::numeric * 100, 2) AS default_pct,
    ROUND(AVG(int_rate), 2) AS avg_rate,
    ROUND(SUM(cash_surplus) * 100 / NULLIF(SUM(funded_amnt), 0), 2) AS cash_return_pct,
    ROUND(SUM(unrepaid_principal) / 1000000.0, 2) AS unrepaid_m
FROM public.loans
GROUP BY grade, term_months;


-- View 2: Vintage analysis

CREATE OR REPLACE VIEW public.v_vintage AS
SELECT
    vintage,
    COUNT(*) AS loans,
    ROUND(AVG(is_default)::numeric * 100, 2) AS default_pct,
    ROUND(AVG(int_rate), 2) AS avg_rate,
    ROUND(SUM(cash_surplus) * 100 / NULLIF(SUM(funded_amnt), 0), 2) AS cash_return_pct
FROM public.loans
GROUP BY vintage;


-- View 3: Borrower risk segmentation

CREATE OR REPLACE VIEW public.v_segments AS
SELECT
    CASE
        WHEN dti < 10 THEN '1. DTI <10'
        WHEN dti < 20 THEN '2. DTI 10-20'
        WHEN dti < 30 THEN '3. DTI 20-30'
        ELSE '4. DTI 30+'
    END AS dti_band,

    CASE
        WHEN fico IS NULL THEN '5. FICO Missing'
        WHEN fico < 680 THEN '1. FICO <680'
        WHEN fico < 720 THEN '2. FICO 680-719'
        WHEN fico < 760 THEN '3. FICO 720-759'
        ELSE '4. FICO 760+'
    END AS fico_band,

    term_months,
    COUNT(*) AS loans,
    ROUND(AVG(is_default)::numeric * 100, 2) AS default_pct,
    ROUND(SUM(cash_surplus) * 100 / NULLIF(SUM(funded_amnt), 0), 2) AS cash_return_pct
FROM public.loans
WHERE dti IS NOT NULL
GROUP BY 1, 2, 3;


-- 2. DOES PRICING COVER RISK?

SELECT
    *
FROM public.v_grade_term
ORDER BY grade, term_months;


-- 3. IDENTIFY NEGATIVE CASH-RETURN COMBINATIONS

SELECT *
FROM public.v_grade_term
WHERE cash_return_pct < 0
ORDER BY cash_return_pct;


-- 4. COMPARE DEFAULT RATES BETWEEN LOAN TERMS

SELECT
    grade,
    term_months,
    default_pct,
    cash_return_pct,
    ROUND(
        default_pct - LAG(default_pct)
        OVER (PARTITION BY grade ORDER BY term_months),
        2
    ) AS default_gap_vs_36
FROM public.v_grade_term
ORDER BY grade, term_months;


-- 5. WHERE DOES UNREPAID PRINCIPAL SIT?

SELECT
    grade,
    ROUND(SUM(unrepaid_principal) / 1000000.0, 2) AS unrepaid_m,
    ROUND(
        100.0 * SUM(unrepaid_principal) /
        NULLIF(SUM(SUM(unrepaid_principal)) OVER (), 0),
        2
    ) AS share_pct
FROM public.loans
GROUP BY grade
ORDER BY grade;


-- 6. VINTAGE TREND: IS QUALITY DETERIORATING?

SELECT *
FROM public.v_vintage
ORDER BY vintage;


-- 7. BORROWER RISK SEGMENTS

SELECT *
FROM public.v_segments
ORDER BY cash_return_pct
LIMIT 10;


-- LOAN PURPOSE ANALYSIS

SELECT
    purpose,
    COUNT(*) AS loans,
    ROUND(AVG(is_default)::numeric * 100, 2) AS default_pct,
    ROUND(
        SUM(cash_surplus) * 100 / NULLIF(SUM(funded_amnt), 0),
        2
    ) AS cash_return_pct
FROM public.loans
GROUP BY purpose
ORDER BY default_pct DESC;


-- 8. HISTORICAL EXPOSURE IN NEGATIVE CASH-RETURN COMBINATIONS

SELECT
    COUNT(*) AS loans_affected,
    ROUND(SUM(cash_surplus) / 1000000.0, 2) AS cash_surplus_m,
    ROUND(SUM(funded_amnt) / 1000000.0, 2) AS funded_m
FROM public.loans
WHERE (grade, term_months) IN (
    SELECT grade, term_months
    FROM public.v_grade_term
    WHERE cash_return_pct < 0
);
