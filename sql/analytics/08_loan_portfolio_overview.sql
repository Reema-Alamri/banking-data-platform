-- 08_loan_portfolio_overview.sql
-- Purpose: High-level loan portfolio overview

SELECT
    COUNT(*) AS total_loans,

    ROUND(
        SUM(loan_amount),
        2
    ) AS total_loan_value,

    ROUND(
        AVG(loan_amount),
        2
    ) AS average_loan_amount,

    ROUND(
        MIN(loan_amount),
        2
    ) AS minimum_loan_amount,

    ROUND(
        MAX(loan_amount),
        2
    ) AS maximum_loan_amount,

    ROUND(
        AVG(interest_rate),
        2
    ) AS average_interest_rate

FROM warehouse.fact_loan;
