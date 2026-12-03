CREATE TABLE IF NOT EXISTS raw.accounts (
    account_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50) NOT NULL,
    account_type VARCHAR(50) NOT NULL,
    balance_usd NUMERIC(12,2) NOT NULL,
    open_date DATE NOT NULL
);
