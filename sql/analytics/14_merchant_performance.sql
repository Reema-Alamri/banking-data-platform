-- 14_merchant_performance.sql
-- Purpose: Create a merchant-level performance and data-quality summary

SELECT
    dm.merchant_id,
    dm.merchant_name,
    dm.city,

    COUNT(ft.transaction_key) AS transaction_count,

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
    ) AS invalid_transaction_count,

    ROUND(
        SUM(ft.amount_usd),
        2
    ) AS total_transaction_value,

    ROUND(
        SUM(
            CASE
                WHEN ft.transaction_date_valid = TRUE
                THEN ft.amount_usd
                ELSE 0
            END
        ),
        2
    ) AS valid_transaction_value,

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

LIMIT 20;
