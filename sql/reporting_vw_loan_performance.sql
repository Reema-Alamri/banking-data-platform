-- reporting_vw_loan_performance.sql
-- Purpose: Create a reporting-ready loan view for BI tools

CREATE OR REPLACE VIEW reporting.vw_loan_performance AS

SELECT
    fl.loan_key,
    fl.loan_id,

    -- Date attributes
    dd.full_date AS loan_start_date,
    dd.year AS loan_start_year,
    dd.quarter AS loan_start_quarter,
    dd.month AS loan_start_month,
    dd.month_name AS loan_start_month_name,

    -- Customer attributes
    dc.customer_key,
    dc.customer_id,
    dc.first_name,
    dc.last_name,
    dc.city AS customer_city,
    dc.credit_score,
    dc.created_date AS customer_created_date,

    -- Loan measures
    fl.loan_amount,
    fl.interest_rate,

    -- Data quality
    fl.loan_date_valid,

    CASE
        WHEN fl.loan_date_valid = TRUE
        THEN 'Valid'
        ELSE 'Invalid'
    END AS loan_quality,

    -- Interest rate segmentation
    CASE
        WHEN fl.interest_rate < 5 THEN '< 5%'
        WHEN fl.interest_rate < 7 THEN '5% - <7%'
        WHEN fl.interest_rate < 9 THEN '7% - <9%'
        WHEN fl.interest_rate < 11 THEN '9% - <11%'
        ELSE '11%+'
    END AS interest_rate_band

FROM warehouse.fact_loan fl

JOIN warehouse.dim_date dd
    ON fl.start_date_key = dd.date_key

JOIN warehouse.dim_customer dc
    ON fl.customer_key = dc.customer_key;
