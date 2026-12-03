CREATE TABLE IF NOT EXISTS staging.customers (
    customer_id        VARCHAR(50)  PRIMARY KEY,
    first_name         VARCHAR(100) NOT NULL,
    last_name          VARCHAR(100) NOT NULL,
    email              VARCHAR(255),
    city               VARCHAR(100),
    credit_score       INTEGER,
    created_date       DATE,
    created_date_valid BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE IF NOT EXISTS staging.merchants (
    merchant_id   VARCHAR(50)  PRIMARY KEY,
    merchant_name VARCHAR(255) NOT NULL,
    city          VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS warehouse.dim_card (
    card_key        BIGSERIAL PRIMARY KEY,
    card_id         VARCHAR(50) NOT NULL UNIQUE,
    account_key     BIGINT      NOT NULL,
    card_type       VARCHAR(50) NOT NULL,
    expiration_date DATE        NOT NULL,
    CONSTRAINT fk_dim_card_account FOREIGN KEY (account_key)
        REFERENCES warehouse.dim_account(account_key)
);
