INSERT INTO audit.data_quality_results
    (run_id, check_name, check_category, table_name, failed_rows, status)
SELECT r.run_id,
       'Validity: loans starting before customer creation date',
       'Validity',
       'staging.loans',
       x.failed,
       CASE WHEN x.failed = 0 THEN 'PASS' ELSE 'FAIL' END
FROM (SELECT run_id FROM audit.etl_audit_log
      WHERE pipeline_name = 'quality_checks'
      ORDER BY run_id DESC LIMIT 1) r,
     (SELECT COUNT(*) AS failed
      FROM staging.loans l
      JOIN staging.customers c ON c.customer_id = l.customer_id
      WHERE l.start_date < c.created_date) x;

SELECT check_name, failed_rows, status
FROM audit.data_quality_results
WHERE check_name LIKE 'Validity: loans starting%'
ORDER BY check_id DESC LIMIT 1;
