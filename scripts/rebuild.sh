#!/bin/bash
set -e

DB="${1:?Usage: rebuild.sh <database_name>}"
if [ "$DB" = "banking_platform" ]; then
  echo "Refusing to rebuild the main database. Use a test database name."
  exit 1
fi

cd "$(dirname "$0")/.."
source .venv/bin/activate
export PG_DSN="dbname=$DB"

echo "Rebuilding database: $DB"
dropdb --if-exists "$DB"
createdb "$DB"

echo "1/8 Schema (schemas, tables, constraints, indexes)..."
psql -d "$DB" -v ON_ERROR_STOP=1 -q -f sql/00_schema.sql

echo "2/8 Date dimension and helper functions..."
psql -d "$DB" -v ON_ERROR_STOP=1 -q -f sql/00b_dim_date.sql
psql -d "$DB" -v ON_ERROR_STOP=1 -q -f sql/03_helpers.sql

echo "3/8 Loading RAW from CSV..."
python src/etl/load_raw.py

echo "4/8 Staging: customers and merchants..."
psql -d "$DB" -v ON_ERROR_STOP=1 -q -f sql/05_staging_load.sql

echo "5/8 Staging: accounts, cards, loans, transactions..."
psql -d "$DB" -v ON_ERROR_STOP=1 -q -f sql/06_staging_load_facts.sql

echo "6/8 Warehouse load..."
psql -d "$DB" -v ON_ERROR_STOP=1 -q -f sql/07_warehouse_load.sql

echo "7/8 Quality checks..."
psql -d "$DB" -v ON_ERROR_STOP=1 -q -f sql/08_quality_checks.sql

echo "8/8 Loan consistency check..."
psql -d "$DB" -v ON_ERROR_STOP=1 -q -f sql/09_loan_consistency_check.sql

echo "Rebuild finished: $DB"
