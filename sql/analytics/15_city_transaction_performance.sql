-- 15_city_transaction_performance.sql
-- Purpose: Analyze transaction performance by merchant city

SELECT
    dm.city,

    COUNT(DISTINCT dm.merchant_key) AS merchant_count,

    COUNT(ft.transaction_key) AS transaction_count,

    ROUND(
        SUM(ft.amount_usd),
        2
    ) AS total_transaction_value,

    ROUND(
        AVG(ft.amount_usd),
        2
    ) AS average_transaction_value,

    COUNT(
        CASE
            WHEN ft.transaction_date_valid = TRUE
            THEN ft.transaction_key
        END
    ) AS valid_transaction_count,

    COUNT(
        CASE
            WHEN ft.transaction_date_valid = FALSE
            THEN ft.transaction_key
        END
    ) AS invalid_transaction_count

FROM warehouse.fact_transaction ft

JOIN warehouse.dim_merchant dm
    ON ft.merchant_key = dm.merchant_key

GROUP BY
    dm.city

ORDER BY
    total_transaction_value DESC

LIMIT 20;
