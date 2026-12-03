-- 01_transaction_overview.sql
-- Purpose: High-level transaction performance overview

SELECT
    COUNT(*) AS total_transactions,
    ROUND(SUM(amount_usd), 2) AS total_transaction_value,
    ROUND(AVG(amount_usd), 2) AS average_transaction_value,
    ROUND(MIN(amount_usd), 2) AS minimum_transaction_value,
    ROUND(MAX(amount_usd), 2) AS maximum_transaction_value
FROM warehouse.fact_transaction;
