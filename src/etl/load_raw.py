import os
import csv
from pathlib import Path

import psycopg

PROJECT_ROOT = Path(__file__).resolve().parents[2]
DATA_DIR = PROJECT_ROOT / "data" / "raw" / "core_banking"
DSN = os.environ.get("PG_DSN", "dbname=banking_platform")
TABLES = ["customers", "merchants", "accounts", "cards", "loans", "transactions"]


def load_raw():
    with psycopg.connect(DSN) as conn:
        with conn.transaction():
            with conn.cursor() as cur:
                cur.execute(
                    "INSERT INTO audit.etl_audit_log (pipeline_name, target_table, status) "
                    "VALUES ('load_raw', 'raw.*', 'RUNNING') RETURNING run_id"
                )
                run_id = cur.fetchone()[0]
                total = 0

                for table in TABLES:
                    path = DATA_DIR / f"{table}.csv"
                    with path.open(encoding="utf-8", newline="") as f:
                        columns = next(csv.reader(f))

                    cur.execute(f"TRUNCATE raw.{table}")
                    with cur.copy(
                        f"COPY raw.{table} ({', '.join(columns)}) "
                        "FROM STDIN WITH (FORMAT csv, HEADER true)"
                    ) as copy, path.open("rb") as f:
                        while chunk := f.read(1 << 20):
                            copy.write(chunk)

                    total += cur.rowcount
                    print(f"✅ raw.{table}: {cur.rowcount:,} rows")

                cur.execute(
                    "UPDATE audit.etl_audit_log SET status = 'SUCCESS', "
                    "rows_loaded = %s, finished_at = clock_timestamp() WHERE run_id = %s",
                    (total, run_id),
                )
    print(f"Done: {total:,} rows loaded into raw.* in one transaction.")


def log_failure(message):
    with psycopg.connect(DSN, autocommit=True) as conn:
        conn.execute(
            "INSERT INTO audit.etl_audit_log "
            "(pipeline_name, target_table, status, error_message, finished_at) "
            "VALUES ('load_raw', 'raw.*', 'FAILED', %s, clock_timestamp())",
            (message,),
        )


if __name__ == "__main__":
    try:
        load_raw()
    except Exception as exc:
        log_failure(str(exc))
        raise
