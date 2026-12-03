EXPLAIN (ANALYZE, BUFFERS)
SELECT customer_key, SUM(amount_usd) AS total_spent
FROM warehouse.fact_transaction
WHERE date_key BETWEEN 20230101 AND 20231231
GROUP BY customer_key;
