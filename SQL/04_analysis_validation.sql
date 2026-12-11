-- LENDING CLUB CREDIT RISK ANALYSIS
-- 04. ANALYSIS VALIDATION


-- 1. COMPARE RECORD COUNTS ACROSS TABLE AND VIEWS

SELECT
    'Original Loans Table' AS source,
    COUNT(*) AS total_loans
FROM public.loans

UNION ALL

SELECT
    'Grade-Term View',
    SUM(loans)
FROM public.v_grade_term

UNION ALL

SELECT
    'Vintage View',
    SUM(loans)
FROM public.v_vintage

UNION ALL

SELECT
    'Borrower Segments View',
    SUM(loans)
FROM public.v_segments;

-- 2. CHECK MISSING VALUES IN IMPORTANT COLUMNS

SELECT
    COUNT(*) AS total_loans,
    COUNT(*) FILTER (WHERE grade IS NULL) AS missing_grade,
    COUNT(*) FILTER (WHERE term_months IS NULL) AS missing_term,
    COUNT(*) FILTER (WHERE vintage IS NULL) AS missing_vintage,
    COUNT(*) FILTER (WHERE dti IS NULL) AS missing_dti,
    COUNT(*) FILTER (WHERE fico IS NULL) AS missing_fico,
    COUNT(*) FILTER (WHERE funded_amnt IS NULL) AS missing_funded_amount,
    COUNT(*) FILTER (WHERE is_default IS NULL) AS missing_default_flag
FROM public.loans;

-- 3. VALIDATE DEFAULT FLAG DISTRIBUTION

SELECT
    is_default,
    COUNT(*) AS total_loans,
    ROUND(AVG(funded_amnt), 2) AS average_funded_amount,
    ROUND(SUM(funded_amnt), 2) AS total_funded_amount
FROM public.loans
GROUP BY is_default
ORDER BY is_default;