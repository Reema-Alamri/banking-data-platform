CREATE SCHEMA IF NOT EXISTS audit;

CREATE TABLE IF NOT EXISTS audit.etl_audit_log (
    run_id         BIGSERIAL PRIMARY KEY,
    pipeline_name  TEXT        NOT NULL,
    source_table   TEXT,
    target_table   TEXT,
    rows_extracted INTEGER,
    rows_loaded    INTEGER,
    rows_rejected  INTEGER,
    started_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    finished_at    TIMESTAMPTZ,
    status         TEXT        NOT NULL CHECK (status IN ('RUNNING','SUCCESS','FAILED')),
    error_message  TEXT
);

CREATE TABLE IF NOT EXISTS audit.data_quality_results (
    check_id       BIGSERIAL PRIMARY KEY,
    run_id         BIGINT REFERENCES audit.etl_audit_log(run_id),
    check_name     TEXT   NOT NULL,
    check_category TEXT   NOT NULL CHECK (check_category IN
                   ('Completeness','Uniqueness','Validity','Consistency',
                    'Referential Integrity','Reconciliation')),
    table_name     TEXT   NOT NULL,
    failed_rows    BIGINT NOT NULL,
    status         TEXT   NOT NULL CHECK (status IN ('PASS','FAIL')),
    checked_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS audit.rejected_records (
    rejected_id  BIGSERIAL PRIMARY KEY,
    run_id       BIGINT REFERENCES audit.etl_audit_log(run_id),
    source_table TEXT  NOT NULL,
    record_key   TEXT,
    reason       TEXT  NOT NULL,
    payload      JSONB,
    rejected_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
