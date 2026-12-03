INSERT INTO audit.etl_audit_log (pipeline_name, target_table, status)
VALUES ('quality_checks', 'warehouse.*', 'RUNNING')
RETURNING run_id \gset

INSERT INTO audit.data_quality_results
    (run_id, check_name, check_category, table_name, failed_rows, status)
SELECT :run_id, v.check_name, v.category, v.table_name, v.failed,
       CASE WHEN v.failed = 0 THEN 'PASS' ELSE 'FAIL' END
FROM (VALUES
    ('Reconciliation: customers RAW vs WAREHOUSE', 'Reconciliation', 'warehouse.dim_customer',
        ABS((SELECT COUNT(*) FROM raw.customers) - (SELECT COUNT(*) FROM warehouse.dim_customer))),
    ('Reconciliation: merchants RAW vs WAREHOUSE', 'Reconciliation', 'warehouse.dim_merchant',
        ABS((SELECT COUNT(*) FROM raw.merchants) - (SELECT COUNT(*) FROM warehouse.dim_merchant))),
    ('Reconciliation: accounts RAW vs WAREHOUSE', 'Reconciliation', 'warehouse.dim_account',
        ABS((SELECT COUNT(*) FROM raw.accounts) - (SELECT COUNT(*) FROM warehouse.dim_account))),
    ('Reconciliation: cards RAW vs WAREHOUSE', 'Reconciliation', 'warehouse.dim_card',
        ABS((SELECT COUNT(*) FROM raw.cards) - (SELECT COUNT(*) FROM warehouse.dim_card))),
    ('Reconciliation: loans RAW vs WAREHOUSE', 'Reconciliation', 'warehouse.fact_loan',
        ABS((SELECT COUNT(*) FROM raw.loans) - (SELECT COUNT(*) FROM warehouse.fact_loan))),
    ('Reconciliation: transactions RAW vs WAREHOUSE', 'Reconciliation', 'warehouse.fact_transaction',
        ABS((SELECT COUNT(*) FROM raw.transactions) - (SELECT COUNT(*) FROM warehouse.fact_transaction))),
    ('Reconciliation: transaction amount total RAW vs WAREHOUSE', 'Reconciliation', 'warehouse.fact_transaction',
        CASE WHEN (SELECT SUM(amount_usd) FROM raw.transactions) = (SELECT SUM(amount_usd) FROM warehouse.fact_transaction)
             THEN 0 ELSE 1 END),
    ('Uniqueness: duplicate transaction_id in RAW', 'Uniqueness', 'raw.transactions',
        (SELECT COUNT(*) - COUNT(DISTINCT transaction_id) FROM raw.transactions)),
    ('Completeness: missing customer names in STAGING', 'Completeness', 'staging.customers',
        (SELECT COUNT(*) FROM staging.customers WHERE first_name IS NULL OR last_name IS NULL)),
    ('Referential Integrity: cards without account in STAGING', 'Referential Integrity', 'staging.cards',
        (SELECT COUNT(*) FROM staging.cards c LEFT JOIN staging.accounts a ON a.account_id = c.account_id
         WHERE a.account_id IS NULL)),
    ('Referential Integrity: transactions without merchant in WAREHOUSE', 'Referential Integrity', 'warehouse.fact_transaction',
        (SELECT COUNT(*) FROM raw.transactions t LEFT JOIN raw.merchants m ON m.merchant_id = t.merchant_id
         WHERE m.merchant_id IS NULL)),
    ('Validity: transactions dated before account open date', 'Validity', 'warehouse.fact_transaction',
        (SELECT COUNT(*) FROM warehouse.fact_transaction WHERE NOT transaction_date_valid)),
    ('Validity: loans with invalid start date', 'Validity', 'warehouse.fact_loan',
        (SELECT COUNT(*) FROM warehouse.fact_loan WHERE NOT loan_date_valid))
) AS v(check_name, category, table_name, failed);

UPDATE audit.etl_audit_log
SET status = 'SUCCESS', finished_at = clock_timestamp()
WHERE run_id = :run_id;

SELECT check_name, failed_rows, status
FROM audit.data_quality_results
WHERE run_id = :run_id
ORDER BY check_id;
