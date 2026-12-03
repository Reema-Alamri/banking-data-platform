CREATE TABLE IF NOT EXISTS warehouse.dim_account (
    account_key BIGSERIAL PRIMARY KEY,
    account_id VARCHAR(50) NOT NULL UNIQUE,
    customer_key BIGINT NOT NULL,
    account_type VARCHAR(50) NOT NULL,
    open_date DATE NOT NULL,
    balance_usd NUMERIC(12,2) NOT NULL,
    account_date_valid BOOLEAN NOT NULL,

    CONSTRAINT fk_dim_account_customer
        FOREIGN KEY (customer_key)
        REFERENCES warehouse.dim_customer(customer_key)
);
