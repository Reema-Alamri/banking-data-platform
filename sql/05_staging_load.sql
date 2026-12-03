BEGIN;

TRUNCATE staging.customers, staging.merchants;

INSERT INTO staging.customers
    (customer_id, first_name, last_name, email, city, credit_score, created_date, created_date_valid)
SELECT
    customer_id,
    first_name,
    last_name,
    email,
    city,
    credit_score,
    staging.safe_ts(created_at)::date,
    staging.safe_ts(created_at) IS NOT NULL
FROM raw.customers;

INSERT INTO staging.merchants (merchant_id, merchant_name, city)
SELECT merchant_id, merchant_name, city
FROM raw.merchants;

COMMIT;
