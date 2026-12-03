CREATE TABLE IF NOT EXISTS raw.cards (
    card_id VARCHAR(50) PRIMARY KEY,
    account_id VARCHAR(50) NOT NULL,
    card_type VARCHAR(50) NOT NULL,
    expiration_date DATE NOT NULL
);
