# Banking Data Platform

An end-to-end data engineering project that simulates a banking data environment: synthetic data, a multi-layer PostgreSQL warehouse, a repeatable ETL pipeline, a data quality framework, and performance tuning.

> All data is synthetic. No real customer data is used.

## Data source

- **Origin:** synthetic datasets generated for this project (customers, accounts, cards, loans, merchants, transactions).
- **Format:** CSV files in `data/raw/core_banking/`, one per table. The transactions file was extracted from a SQL `INSERT` script by `src/etl/extract_transactions.py`.
- **Volume:** 1,260,000 rows across six tables (1,000,000 of them transactions).
- **Repository:** the CSV files are not committed to Git. Place them in `data/raw/core_banking/` before running the pipeline.

## Architecture

```mermaid
flowchart LR
    A[Synthetic CSV files] -->|load_raw.py: COPY in one transaction| B[(RAW)]
    B -->|05, 06: typing and validity flags| C[(STAGING)]
    C -->|07: dimensions and facts| D[(WAREHOUSE<br/>Star Schema)]
    B -.-> E[(AUDIT)]
    C -.-> E
    D -.-> E
    D -->|08, 09: reconciliation and quality checks| E
```

- **RAW:** source data as loaded, typed, no business rules. Full refresh via `COPY` inside one transaction.
- **STAGING:** cleaned data with validity flags (`*_date_valid`). Invalid rows are flagged, not deleted.
- **WAREHOUSE:** dimensions (`dim_customer`, `dim_merchant`, `dim_account`, `dim_card`, `dim_date`) and facts (`fact_transaction`, `fact_loan`).
- **AUDIT:** run log, quality results, and rejected records (see below).

## Schema summary

| Schema | Tables | Notes |
|---|---|---|
| raw | 6 | No constraints beyond keys and NOT NULL |
| staging | 6 | Typed, validated, validity flags |
| warehouse | 7 | Star schema, surrogate keys, FK constraints |
| audit | 3 | Run log, quality results, rejected records |

Total: 22 tables, 10 foreign keys (8 in warehouse, 2 in audit).

## Audit layer

- **`audit.etl_audit_log`:** one row per pipeline run. Currently written by `load_raw.py` (on success or failure) and by the quality checks script. Staging and warehouse loads do not write to it yet, which is listed under future work.
- **`audit.data_quality_results`:** one row per quality check, linked to the run that produced it. Each row has the failed-row count and a PASS or FAIL status.
- **`audit.rejected_records`:** holds rows that cannot be loaded at all, with the reason and the original payload. It is created and ready, but currently empty: the business decision was to flag invalid rows in STAGING and keep them in the warehouse, not to reject them.

## Design decisions

- **Star schema in the warehouse:** facts reference dimensions through surrogate keys. Natural keys (`transaction_id`, `account_id`, ...) are kept as `UNIQUE` to prevent duplicates.
- **No foreign keys in RAW and STAGING:** these layers load and clean data first. Referential integrity is checked by quality checks, so a bad row is reported instead of blocking the load.
- **Full refresh over incremental:** simpler to reason about and verify. Incremental loading is listed as future work.
- **Flag, don't delete:** 501,669 transactions (about 50%) are dated before their account's open date. They are kept in the warehouse with `transaction_date_valid = FALSE` and reported as a FAIL check, so no data is lost and analysts can filter them.
- **Loan validity rule:** a loan is valid only if its start date is on or after the customer's creation date and not in the future. 15,069 of 30,000 loans (about 50%) start before the customer was created. They are flagged with `loan_date_valid = FALSE`, following the same approach as transactions.
- **Business rules as constraints:** `CHECK` constraints on amounts and interest rates, added as `NOT VALID` and then validated.

## Data quality results

| Check | Category | Result |
|---|---|---|
| Row counts RAW vs WAREHOUSE (6 entities) | Reconciliation | PASS |
| Transaction amount total RAW vs WAREHOUSE | Reconciliation | PASS |
| Duplicate `transaction_id` in RAW | Uniqueness | PASS (0) |
| Missing customer names in STAGING | Completeness | PASS (0) |
| Cards without an account in STAGING | Referential Integrity | PASS (0) |
| Transactions without a merchant in RAW | Referential Integrity | PASS (0) |
| Transactions dated before account open date | Validity | FAIL (501,669) |
| Loans starting before customer creation date | Validity | FAIL (15,069) |

## Performance

Query: total spend per customer for 2023 over a 1,000,000-row fact table.

| Version | Plan | Execution time |
|---|---|---|
| No index | Seq Scan | ~314 ms |
| `idx_fact_txn_date_cover` on `date_key` INCLUDE (`customer_key`, `amount_usd`) | Index Only Scan | ~156 ms |

Measured once per version on a local machine, so treat the numbers as indicative.

## How to run

Requirements: PostgreSQL, Python 3.12, and a virtual environment with `psycopg[binary]`.

```bash
python -m venv .venv && source .venv/bin/activate
pip install "psycopg[binary]"

# One-time setup
psql -d banking_platform -f sql/01_audit.sql
psql -d banking_platform -f sql/04_schema_additions.sql
psql -d banking_platform -f sql/02_business_checks.sql

# Full pipeline (load, stage, warehouse, quality checks)
bash scripts/run_all.sh
```

## Known limitations and future work

- `fact_transaction` stores the date only (`date_key`), not the transaction time.
- `dim_card` has no validity flag yet; its check is reported in STAGING.
- Staging and warehouse loads do not write to `etl_audit_log` yet.
- Full refresh only. Incremental loading is the next step.
- Orchestration is a shell script. Airflow or Docker are not used.
- Power BI report is not included.

## Repository structure

```
sql/       DDL, business rules, staging and warehouse loads, quality checks
src/etl/   Python loaders and extractors
scripts/   run_all.sh (full pipeline)
data/      CSV inputs (synthetic, not committed)
```
