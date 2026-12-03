-- 05_account_activity_rate.sql
-- Purpose: Measure the proportion of accounts with transaction activity

SELECT
    da.account_type,

    COUNT(DISTINCT da.account_key) AS total_accounts,

    COUNT(DISTINCT ft.account_key) AS active_accounts,

    ROUND(
        100.0 * COUNT(DISTINCT ft.account_key)
        / NULLIF(COUNT(DISTINCT da.account_key), 0),
        2
    ) AS activity_rate_pct

FROM warehouse.dim_account da

LEFT JOIN warehouse.fact_transaction ft
    ON da.account_key = ft.account_key

GROUP BY
    da.account_type

ORDER BY
    activity_rate_pct DESC;
