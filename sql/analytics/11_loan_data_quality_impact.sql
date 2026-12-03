-- 11_loan_data_quality_impact.sql
-- Purpose: Measure the impact of loan date quality issues
-- on the overall loan portfolio

SELECT
    CASE
        WHEN loan_date_valid = TRUE THEN 'Valid'
        ELSE 'Invalid'
    END AS loan_quality,

    COUNT(*) AS loan_count,

    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS loan_share_pct,

    ROUND(
        SUM(loan_amount),
        2
    ) AS total_loan_value,

    ROUND(
        100.0 * SUM(loan_amount)
        / SUM(SUM(loan_amount)) OVER (),
        2
    ) AS loan_value_share_pct,

    ROUND(
        AVG(loan_amount),
        2
    ) AS average_loan_amount,

    ROUND(
        AVG(interest_rate),
        2
    ) AS average_interest_rate

FROM warehouse.fact_loan

GROUP BY loan_date_valid

ORDER BY loan_quality;
