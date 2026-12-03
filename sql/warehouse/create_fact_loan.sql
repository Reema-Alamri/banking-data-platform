CREATE TABLE IF NOT EXISTS warehouse.fact_loan (
    loan_key BIGSERIAL PRIMARY KEY,
    loan_id VARCHAR(50) NOT NULL UNIQUE,
    customer_key BIGINT NOT NULL,
    start_date_key INTEGER NOT NULL,
    loan_amount NUMERIC(12,2) NOT NULL,
    interest_rate NUMERIC(5,2) NOT NULL,
    loan_date_valid BOOLEAN NOT NULL,

    CONSTRAINT fk_fact_loan_customer
        FOREIGN KEY (customer_key)
        REFERENCES warehouse.dim_customer(customer_key),

    CONSTRAINT fk_fact_loan_date
        FOREIGN KEY (start_date_key)
        REFERENCES warehouse.dim_date(date_key)
);
