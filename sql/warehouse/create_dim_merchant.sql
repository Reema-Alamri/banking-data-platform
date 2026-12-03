CREATE TABLE IF NOT EXISTS warehouse.dim_merchant (
    merchant_key BIGSERIAL PRIMARY KEY,
    merchant_id VARCHAR(50) NOT NULL UNIQUE,
    merchant_name VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL
);
