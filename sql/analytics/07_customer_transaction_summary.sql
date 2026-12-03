-- 07_customer_transaction_summary.sql
-- Purpose: Create a customer-level transaction summary
-- Includes overall and data-quality-aware transaction metrics

SELECT
    dc.customer_id,
    dc.first_name,
    dc.last_name,
    dc.credit_score,

    COUNT(DISTINCT da.account_key) AS account_count,

    COUNT(ft.transaction_key) AS transaction_count,

    COUNT(
        CASE
            WHEN ft.transaction_date_valid = TRUE
            THEN ft.transaction_key
        END
    ) AS valid_transaction_count,

    ROUND(
        COALESCE(SUM(ft.amount_usd), 0),
        2
    ) AS total_transaction_value,

    ROUND(
        COALESCE(
            SUM(
                CASE
                    WHEN ft.transaction_date_valid = TRUE
                    THEN ft.amount_usd
                    ELSE 0
                END
            ),
            0
        ),
        2
    ) AS valid_transaction_value,

    ROUND(
        COALESCE(AVG(ft.amount_usd), 0),
        2
    ) AS average_transaction_value,

    ROUND(
        COALESCE(
            AVG(
                CASE
                    WHEN ft.transaction_date_valid = TRUE
                    THEN ft.amount_usd
                END
            ),
            0
        ),
        2
    ) AS valid_average_transaction_value

FROM warehouse.dim_customer dc

LEFT JOIN warehouse.dim_account da
    ON dc.customer_key = da.customer_key

LEFT JOIN warehouse.fact_transaction ft
    ON da.account_key = ft.account_key

GROUP BY
    dc.customer_id,
    dc.first_name,
    dc.last_name,
    dc.credit_score

ORDER BY
    total_transaction_value DESC NULLS LAST

LIMIT 10;
