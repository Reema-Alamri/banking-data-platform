-- 04_transaction_by_account_type.sql
-- Purpose: Analyze transaction performance by account type

SELECT
    da.account_type,
    COUNT(*) AS transaction_count,
    ROUND(SUM(ft.amount_usd), 2) AS total_transaction_value,
    ROUND(AVG(ft.amount_usd), 2) AS average_transaction_value,
    COUNT(DISTINCT ft.customer_key) AS unique_customers,
    COUNT(DISTINCT ft.account_key) AS active_accounts
FROM warehouse.fact_transaction ft
JOIN warehouse.dim_account da
    ON ft.account_key = da.account_key
GROUP BY
    da.account_type
ORDER BY
    total_transaction_value DESC;
