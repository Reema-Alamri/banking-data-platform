-- 02_monthly_transaction_performance.sql
-- Purpose: Analyze transaction volume and value by month

SELECT
    d.year,
    d.month,
    d.month_name,
    COUNT(*) AS transaction_count,
    ROUND(SUM(ft.amount_usd), 2) AS total_transaction_value,
    ROUND(AVG(ft.amount_usd), 2) AS average_transaction_value
FROM warehouse.fact_transaction ft
JOIN warehouse.dim_date d
    ON ft.date_key = d.date_key
GROUP BY
    d.year,
    d.month,
    d.month_name
ORDER BY
    d.year,
    d.month;
