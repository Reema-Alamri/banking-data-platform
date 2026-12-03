CREATE TABLE IF NOT EXISTS raw.transactions (
    transaction_id VARCHAR(50) PRIMARY KEY,
    account_id VARCHAR(50) NOT NULL,
    merchant_id VARCHAR(50) NOT NULL,
    amount_usd NUMERIC(12,2) NOT NULL,
    transaction_date TIMESTAMP NOT NULL
);
