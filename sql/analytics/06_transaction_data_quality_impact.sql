-- 06_transaction_data_quality_impact.sql
-- Purpose: Measure the business impact of transaction date quality issues

SELECT
    CASE
        WHEN transaction_date_valid = TRUE THEN 'Valid'
        ELSE 'Invalid'
    END AS transaction_quality,

    COUNT(*) AS transaction_count,

    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS transaction_share_pct,

    ROUND(SUM(amount_usd), 2) AS total_transaction_value,

    ROUND(
        100.0 * SUM(amount_usd)
        / SUM(SUM(amount_usd)) OVER (),
        2
    ) AS transaction_value_share_pct,

    ROUND(AVG(amount_usd), 2) AS average_transaction_value,

    COUNT(DISTINCT account_key) AS affected_accounts

FROM warehouse.fact_transaction

GROUP BY
    transaction_date_valid

ORDER BY
    transaction_quality;
