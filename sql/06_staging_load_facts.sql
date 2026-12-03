BEGIN;

TRUNCATE staging.transactions, staging.cards, staging.loans, staging.accounts;

INSERT INTO staging.accounts
    (account_id, customer_id, account_type, balance_usd, open_date, account_date_valid)
SELECT
    account_id, customer_id, account_type, balance_usd, open_date,
    open_date <= CURRENT_DATE
FROM raw.accounts;

INSERT INTO staging.cards
    (card_id, account_id, card_type, expiration_date, card_date_valid)
SELECT
    c.card_id, c.account_id, c.card_type, c.expiration_date,
    (a.open_date IS NOT NULL AND c.expiration_date >= a.open_date)
FROM raw.cards c
LEFT JOIN staging.accounts a ON a.account_id = c.account_id;

INSERT INTO staging.loans
    (loan_id, customer_id, loan_amount, interest_rate, start_date, loan_date_valid)
SELECT
    l.loan_id, l.customer_id, l.loan_amount, l.interest_rate, l.start_date,
    (c.created_date IS NOT NULL
     AND l.start_date >= c.created_date
     AND l.start_date <= CURRENT_DATE)
FROM raw.loans l
LEFT JOIN staging.customers c ON c.customer_id = l.customer_id;

INSERT INTO staging.transactions
    (transaction_id, account_id, merchant_id, amount_usd, transaction_date, transaction_date_valid)
SELECT
    t.transaction_id, t.account_id, t.merchant_id, t.amount_usd, t.transaction_date,
    (a.open_date IS NOT NULL AND t.transaction_date::date >= a.open_date)
FROM raw.transactions t
LEFT JOIN staging.accounts a ON a.account_id = t.account_id;

COMMIT;
