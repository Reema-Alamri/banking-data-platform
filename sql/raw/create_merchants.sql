CREATE TABLE IF NOT EXISTS raw.merchants (
    merchant_id VARCHAR(50) PRIMARY KEY,
    merchant_name VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL
);
