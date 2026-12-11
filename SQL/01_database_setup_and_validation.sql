-- LENDING CLUB CREDIT RISK ANALYSIS--

-- 01. DATABASE SETUP AND DATA VALIDATION


-- 1. CREATE DATABASE

CREATE DATABASE lending;


-- 2. CREATE LOANS TABLE
-- Run this section after connecting to the lending database

CREATE TABLE public.loans (
    id TEXT PRIMARY KEY,
    loan_amnt NUMERIC(12,2),
    funded_amnt NUMERIC(12,2),
    term_months SMALLINT,
    int_rate NUMERIC(6,2),
    grade CHAR(1),
    sub_grade VARCHAR(5),
    emp_length VARCHAR(30),
    home_ownership VARCHAR(30),
    annual_inc NUMERIC(14,2),
    verification_status VARCHAR(50),
    issue_d DATE,
    vintage SMALLINT,
    loan_status VARCHAR(100),
    is_default SMALLINT CHECK (is_default IN (0,1)),
    purpose VARCHAR(50),
    addr_state CHAR(2),
    dti NUMERIC(8,2),
    fico NUMERIC(5,1),
    revol_util NUMERIC(8,2),
    total_pymnt NUMERIC(14,2),
    total_rec_prncp NUMERIC(14,2),
    recoveries NUMERIC(14,2),
    cash_surplus NUMERIC(14,2),
    unrepaid_principal NUMERIC(14,2)
);


-- 3. CREATE INDEXES

CREATE INDEX IF NOT EXISTS idx_loans_grade
ON public.loans (grade);

CREATE INDEX IF NOT EXISTS idx_loans_vintage
ON public.loans (vintage);

CREATE INDEX IF NOT EXISTS idx_loans_term
ON public.loans (term_months);


-- 4. UPDATE TABLE STATISTICS

ANALYZE public.loans;


-- 5. VALIDATE IMPORTED DATA

SELECT
    COUNT(*) AS total_loans,
    COUNT(DISTINCT id) AS unique_loans,
    ROUND(SUM(funded_amnt), 2) AS total_funded_amount,
    ROUND(AVG(funded_amnt), 2) AS avg_loan_amount,
    ROUND(AVG(is_default)::numeric * 100, 2) AS default_rate_pct,
    ROUND(SUM(cash_surplus) * 100 /
          NULLIF(SUM(funded_amnt), 0), 2) AS cash_return_pct,
    ROUND(SUM(unrepaid_principal) / 1000000000, 2)
          AS unrepaid_principal_bn
FROM public.loans;