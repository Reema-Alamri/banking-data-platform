-- 09_loan_portfolio_by_year.sql
-- Purpose: Analyze loan portfolio by loan start year

SELECT
    d.year,

    COUNT(*) AS loan_count,

    ROUND(
        SUM(fl.loan_amount),
        2
    ) AS total_loan_value,

    ROUND(
        AVG(fl.loan_amount),
        2
    ) AS average_loan_amount,

    ROUND(
        AVG(fl.interest_rate),
        2
    ) AS average_interest_rate

FROM warehouse.fact_loan fl

JOIN warehouse.dim_date d
    ON fl.start_date_key = d.date_key

GROUP BY
    d.year

ORDER BY
    d.year;
