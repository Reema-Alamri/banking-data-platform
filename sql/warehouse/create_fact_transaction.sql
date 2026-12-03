CREATE TABLE IF NOT EXISTS warehouse.fact_transaction (
    transaction_key BIGSERIAL PRIMARY KEY,
    transaction_id VARCHAR(50) NOT NULL UNIQUE,
    date_key INTEGER NOT NULL,
    account_key BIGINT NOT NULL,
    customer_key BIGINT NOT NULL,
    merchant_key BIGINT NOT NULL,
    amount_usd NUMERIC(12,2) NOT NULL,
    transaction_date_valid BOOLEAN NOT NULL,

    CONSTRAINT fk_fact_transaction_date
        FOREIGN KEY (date_key)
        REFERENCES warehouse.dim_date(date_key),

    CONSTRAINT fk_fact_transaction_account
        FOREIGN KEY (account_key)
        REFERENCES warehouse.dim_account(account_key),

    CONSTRAINT fk_fact_transaction_customer
        FOREIGN KEY (customer_key)
        REFERENCES warehouse.dim_customer(customer_key),

    CONSTRAINT fk_fact_transaction_merchant
        FOREIGN KEY (merchant_key)
        REFERENCES warehouse.dim_merchant(merchant_key)
);
