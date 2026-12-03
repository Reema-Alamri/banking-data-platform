-- reporting_vw_transaction_performance.sql
-- Purpose: Create a reporting-ready transaction view for BI tools

CREATE OR REPLACE VIEW reporting.vw_transaction_performance AS

SELECT
    ft.transaction_key,
    ft.transaction_id,

    -- Date attributes
    dd.full_date,
    dd.year,
    dd.quarter,
    dd.month,
    dd.month_name,
    dd.week,
    dd.day,
    dd.day_name,

    -- Customer attributes
    dc.customer_key,
    dc.customer_id,
    dc.first_name,
    dc.last_name,
    dc.city AS customer_city,
    dc.credit_score,
    dc.created_date AS customer_created_date,

    -- Account attributes
    da.account_key,
    da.account_id,
    da.account_type,
    da.open_date AS account_open_date,
    da.balance_usd AS current_account_balance,
    da.account_date_valid,

    -- Merchant attributes
    dm.merchant_key,
    dm.merchant_id,
    dm.merchant_name,
    dm.city AS merchant_city,

    -- Transaction measures
    ft.amount_usd,

    -- Data quality
    ft.transaction_date_valid,

    CASE
        WHEN ft.transaction_date_valid = TRUE
        THEN 'Valid'
        ELSE 'Invalid'
    END AS transaction_quality

FROM warehouse.fact_transaction ft

JOIN warehouse.dim_date dd
    ON ft.date_key = dd.date_key

JOIN warehouse.dim_customer dc
    ON ft.customer_key = dc.customer_key

JOIN warehouse.dim_account da
    ON ft.account_key = da.account_key

JOIN warehouse.dim_merchant dm
    ON ft.merchant_key = dm.merchant_key;
