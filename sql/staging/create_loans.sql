CREATE TABLE IF NOT EXISTS staging.loans (
    loan_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50) NOT NULL,
    loan_amount NUMERIC(12,2) NOT NULL,
    interest_rate NUMERIC(5,2) NOT NULL,
    start_date DATE NOT NULL,

    loan_date_valid BOOLEAN NOT NULL
);
