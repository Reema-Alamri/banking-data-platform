BEGIN;

TRUNCATE warehouse.fact_transaction, warehouse.fact_loan,
         warehouse.dim_card, warehouse.dim_account,
         warehouse.dim_customer, warehouse.dim_merchant
RESTART IDENTITY;

INSERT INTO warehouse.dim_customer
    (customer_id, first_name, last_name, email, city, credit_score, created_date)
SELECT customer_id, first_name, last_name, email, city, credit_score, created_date
FROM staging.customers;

INSERT INTO warehouse.dim_merchant (merchant_id, merchant_name, city)
SELECT merchant_id, merchant_name, city
FROM staging.merchants;

INSERT INTO warehouse.dim_account
    (account_id, customer_key, account_type, balance_usd, open_date, account_date_valid)
SELECT a.account_id, c.customer_key, a.account_type, a.balance_usd, a.open_date, a.account_date_valid
FROM staging.accounts a
JOIN warehouse.dim_customer c ON c.customer_id = a.customer_id;

INSERT INTO warehouse.dim_card
    (card_id, account_key, card_type, expiration_date)
SELECT s.card_id, a.account_key, s.card_type, s.expiration_date
FROM staging.cards s
JOIN warehouse.dim_account a ON a.account_id = s.account_id;

INSERT INTO warehouse.fact_transaction
    (transaction_id, date_key, account_key, customer_key, merchant_key, amount_usd, transaction_date_valid)
SELECT t.transaction_id,
       TO_CHAR(t.transaction_date, 'YYYYMMDD')::int,
       a.account_key,
       a.customer_key,
       m.merchant_key,
       t.amount_usd,
       t.transaction_date_valid
FROM staging.transactions t
JOIN warehouse.dim_account a ON a.account_id = t.account_id
JOIN warehouse.dim_merchant m ON m.merchant_id = t.merchant_id;

INSERT INTO warehouse.fact_loan
    (loan_id, customer_key, start_date_key, loan_amount, interest_rate, loan_date_valid)
SELECT l.loan_id,
       c.customer_key,
       TO_CHAR(l.start_date, 'YYYYMMDD')::int,
       l.loan_amount,
       l.interest_rate,
       l.loan_date_valid
FROM staging.loans l
JOIN warehouse.dim_customer c ON c.customer_id = l.customer_id;

COMMIT;
