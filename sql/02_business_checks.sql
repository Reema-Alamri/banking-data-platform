-- Business rules (added as NOT VALID so existing rows do not block creation).
-- Run once. Then validate with the VALIDATE statements at the end.

ALTER TABLE staging.transactions
  ADD CONSTRAINT chk_stg_txn_amount_nonzero CHECK (amount_usd <> 0) NOT VALID;

ALTER TABLE staging.loans
  ADD CONSTRAINT chk_stg_loan_amount_positive CHECK (loan_amount > 0) NOT VALID;

ALTER TABLE staging.loans
  ADD CONSTRAINT chk_stg_loan_rate_range CHECK (interest_rate BETWEEN 0 AND 100) NOT VALID;

ALTER TABLE warehouse.fact_transaction
  ADD CONSTRAINT chk_fact_txn_amount_nonzero CHECK (amount_usd <> 0) NOT VALID;

ALTER TABLE warehouse.fact_loan
  ADD CONSTRAINT chk_fact_loan_amount_positive CHECK (loan_amount > 0) NOT VALID;

ALTER TABLE warehouse.fact_loan
  ADD CONSTRAINT chk_fact_loan_rate_range CHECK (interest_rate BETWEEN 0 AND 100) NOT VALID;

-- Validate against existing rows (run after the ADD statements above)
ALTER TABLE staging.transactions VALIDATE CONSTRAINT chk_stg_txn_amount_nonzero;
ALTER TABLE staging.loans VALIDATE CONSTRAINT chk_stg_loan_amount_positive;
ALTER TABLE staging.loans VALIDATE CONSTRAINT chk_stg_loan_rate_range;
ALTER TABLE warehouse.fact_transaction VALIDATE CONSTRAINT chk_fact_txn_amount_nonzero;
ALTER TABLE warehouse.fact_loan VALIDATE CONSTRAINT chk_fact_loan_amount_positive;
ALTER TABLE warehouse.fact_loan VALIDATE CONSTRAINT chk_fact_loan_rate_range;
