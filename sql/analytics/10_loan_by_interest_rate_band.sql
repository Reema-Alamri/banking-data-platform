-- 10_loan_by_interest_rate_band.sql
-- Purpose: Analyze the loan portfolio by interest rate bands

SELECT
    CASE
        WHEN interest_rate < 5 THEN '< 5%'
        WHEN interest_rate < 7 THEN '5% - <7%'
        WHEN interest_rate < 9 THEN '7% - <9%'
        WHEN interest_rate < 11 THEN '9% - <11%'
        ELSE '11%+'
    END AS interest_rate_band,

    COUNT(*) AS loan_count,

    ROUND(
        SUM(loan_amount),
        2
    ) AS total_loan_value,

    ROUND(
        AVG(loan_amount),
        2
    ) AS average_loan_amount,

    ROUND(
        AVG(interest_rate),
        2
    ) AS average_interest_rate

FROM warehouse.fact_loan

GROUP BY
    CASE
        WHEN interest_rate < 5 THEN '< 5%'
        WHEN interest_rate < 7 THEN '5% - <7%'
        WHEN interest_rate < 9 THEN '7% - <9%'
        WHEN interest_rate < 11 THEN '9% - <11%'
        ELSE '11%+'
    END

ORDER BY
    MIN(interest_rate);
