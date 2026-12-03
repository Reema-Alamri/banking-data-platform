-- 03_transaction_yoy.sql
-- Purpose: Compare monthly transaction performance year over year

WITH monthly_transactions AS (
    SELECT
        d.year,
        d.month,
        d.month_name,
        COUNT(*) AS transaction_count,
        SUM(ft.amount_usd) AS total_transaction_value
    FROM warehouse.fact_transaction ft
    JOIN warehouse.dim_date d
        ON ft.date_key = d.date_key
    GROUP BY
        d.year,
        d.month,
        d.month_name
)

SELECT
    year,
    month,
    month_name,
    transaction_count,
    ROUND(total_transaction_value, 2) AS total_transaction_value,

    LAG(transaction_count) OVER (
        PARTITION BY month
        ORDER BY year
    ) AS previous_year_transaction_count,

    ROUND(
        100.0 * (
            transaction_count
            - LAG(transaction_count) OVER (
                PARTITION BY month
                ORDER BY year
            )
        )
        / NULLIF(
            LAG(transaction_count) OVER (
                PARTITION BY month
                ORDER BY year
            ),
            0
        ),
        2
    ) AS transaction_count_yoy_pct,

    ROUND(
        100.0 * (
            total_transaction_value
            - LAG(total_transaction_value) OVER (
                PARTITION BY month
                ORDER BY year
            )
        )
        / NULLIF(
            LAG(total_transaction_value) OVER (
                PARTITION BY month
                ORDER BY year
            ),
            0
        ),
        2
    ) AS transaction_value_yoy_pct

FROM monthly_transactions

ORDER BY
    year,
    month;
