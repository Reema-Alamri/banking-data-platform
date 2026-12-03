-- 12_top_merchants_by_value.sql
-- Purpose: Identify the top merchants by transaction value

SELECT
    dm.merchant_id,
    dm.merchant_name,
    dm.city,

    COUNT(ft.transaction_key) AS transaction_count,

    ROUND(
        SUM(ft.amount_usd),
        2
    ) AS total_transaction_value,

    ROUND(
        AVG(ft.amount_usd),
        2
    ) AS average_transaction_value

FROM warehouse.fact_transaction ft

JOIN warehouse.dim_merchant dm
    ON ft.merchant_key = dm.merchant_key

GROUP BY
    dm.merchant_id,
    dm.merchant_name,
    dm.city

ORDER BY
    total_transaction_value DESC

LIMIT 10;
