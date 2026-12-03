#!/bin/bash
set -e

cd "$(dirname "$0")/.."
source .venv/bin/activate

echo "1/6 Loading RAW from CSV..."
python src/etl/load_raw.py

echo "2/6 Helper functions..."
psql -d banking_platform -v ON_ERROR_STOP=1 -q -f sql/03_helpers.sql

echo "3/6 Staging: customers and merchants..."
psql -d banking_platform -v ON_ERROR_STOP=1 -q -f sql/05_staging_load.sql

echo "4/6 Staging: accounts, cards, loans, transactions..."
psql -d banking_platform -v ON_ERROR_STOP=1 -q -f sql/06_staging_load_facts.sql

echo "5/6 Warehouse load..."
psql -d banking_platform -v ON_ERROR_STOP=1 -q -f sql/07_warehouse_load.sql

echo "6/6 Quality checks..."
psql -d banking_platform -v ON_ERROR_STOP=1 -f sql/08_quality_checks.sql

echo "Pipeline finished."
