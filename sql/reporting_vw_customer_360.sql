-- reporting_vw_customer_360.sql
-- Purpose: Create a customer-level reporting view
-- using pre-aggregated account, transaction, and loan metrics

CREATE OR REPLACE VIEW reporting.vw_customer_360 AS

WITH account_summary AS (
    SELECT
        customer_key,
        COUNT(*) AS account_count,
        ROUND(SUM(balance_usd), 2) AS total_current_balance
    FROM warehouse.dim_account
    GROUP BY customer_key
),

transaction_summary AS (
    SELECT
        customer_key,
        COUNT(*) AS transaction_count,
        ROUND(SUM(amount_usd), 2) AS total_transaction_value,
        COUNT(
            CASE
                WHEN transaction_date_valid = TRUE
                THEN transaction_key
            END
        ) AS valid_transaction_count,
        ROUND(
            SUM(
                CASE
                    WHEN transaction_date_valid = TRUE
                    THEN amount_usd
                    ELSE 0
                END
            ),
            2
        ) AS valid_transaction_value
    FROM warehouse.fact_transaction
    GROUP BY customer_key
),

loan_summary AS (
    SELECT
        customer_key,
        COUNT(*) AS loan_count,
        ROUND(SUM(loan_amount), 2) AS total_loan_value,
        ROUND(AVG(interest_rate), 2) AS average_interest_rate,
        COUNT(
            CASE
                WHEN loan_date_valid = TRUE
                THEN loan_key
            END
        ) AS valid_loan_count
    FROM warehouse.fact_loan
    GROUP BY customer_key
)

SELECT
    dc.customer_key,
    dc.customer_id,
    dc.first_name,
    dc.last_name,
    dc.city AS customer_city,
    dc.credit_score,
    dc.created_date AS customer_created_date,

    -- Account metrics
    COALESCE(a.account_count, 0) AS account_count,
    COALESCE(a.total_current_balance, 0) AS total_current_balance,

    -- Transaction metrics
    COALESCE(t.transaction_count, 0) AS transaction_count,
    COALESCE(t.valid_transaction_count, 0) AS valid_transaction_count,
    COALESCE(t.total_transaction_value, 0) AS total_transaction_value,
    COALESCE(t.valid_transaction_value, 0) AS valid_transaction_value,

    -- Loan metrics
    COALESCE(l.loan_count, 0) AS loan_count,
    COALESCE(l.valid_loan_count, 0) AS valid_loan_count,
    COALESCE(l.total_loan_value, 0) AS total_loan_value,
    COALESCE(l.average_interest_rate, 0) AS average_interest_rate

FROM warehouse.dim_customer dc

LEFT JOIN account_summary a
    ON dc.customer_key = a.customer_key

LEFT JOIN transaction_summary t
    ON dc.customer_key = t.customer_key

LEFT JOIN loan_summary l
    ON dc.customer_key = l.customer_key;
