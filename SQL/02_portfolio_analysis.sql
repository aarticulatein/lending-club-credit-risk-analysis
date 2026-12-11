
-- LENDING CLUB CREDIT RISK ANALYSIS
-- 02. PORTFOLIO ANALYSIS


-- 1. OVERALL PORTFOLIO SUMMARY

SELECT
    COUNT(*) AS total_loans,
    ROUND(SUM(funded_amnt), 2) AS total_funded_amount,
    ROUND(AVG(funded_amnt), 2) AS average_loan_amount,
    ROUND(AVG(loan_amnt), 2) AS average_requested_amount,
    ROUND(AVG(int_rate), 2) AS average_interest_rate,
    ROUND(AVG(annual_inc), 2) AS average_annual_income,
    ROUND(AVG(dti), 2) AS average_dti
FROM public.loans;


-- 2. LOAN DISTRIBUTION BY TERM

SELECT
    term_months,
    COUNT(*) AS total_loans,
    ROUND(SUM(funded_amnt), 2) AS total_funded_amount,
    ROUND(AVG(int_rate), 2) AS average_interest_rate
FROM public.loans
GROUP BY term_months
ORDER BY term_months;


-- 3. LOAN DISTRIBUTION BY GRADE

SELECT
    grade,
    COUNT(*) AS total_loans,
    ROUND(SUM(funded_amnt), 2) AS total_funded_amount,
    ROUND(AVG(int_rate), 2) AS average_interest_rate
FROM public.loans
GROUP BY grade
ORDER BY grade;


-- 4. LOAN DISTRIBUTION BY PURPOSE

SELECT
    purpose,
    COUNT(*) AS total_loans,
    ROUND(SUM(funded_amnt), 2) AS total_funded_amount,
    ROUND(AVG(funded_amnt), 2) AS average_loan_amount
FROM public.loans
GROUP BY purpose
ORDER BY total_loans DESC;
