CREATE INDEX IF NOT EXISTS idx_fact_txn_date_cover
    ON warehouse.fact_transaction (date_key) INCLUDE (customer_key, amount_usd);

ANALYZE warehouse.fact_transaction;

EXPLAIN (ANALYZE, BUFFERS)
SELECT customer_key, SUM(amount_usd) AS total_spent
FROM warehouse.fact_transaction
WHERE date_key BETWEEN 20230101 AND 20231231
GROUP BY customer_key;
