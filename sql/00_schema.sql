--
-- PostgreSQL database dump
--


-- Dumped from database version 18.6 (Homebrew)
-- Dumped by pg_dump version 18.6 (Homebrew)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: audit; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA audit;


--
-- Name: raw; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA raw;


--
-- Name: staging; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA staging;


--
-- Name: warehouse; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA warehouse;


--
-- Name: safe_ts(text); Type: FUNCTION; Schema: staging; Owner: -
--

CREATE FUNCTION staging.safe_ts(v text) RETURNS timestamp without time zone
    LANGUAGE plpgsql IMMUTABLE
    AS $$
BEGIN
    RETURN v::timestamp;
EXCEPTION WHEN others THEN
    RETURN NULL;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: data_quality_results; Type: TABLE; Schema: audit; Owner: -
--

CREATE TABLE audit.data_quality_results (
    check_id bigint NOT NULL,
    run_id bigint,
    check_name text NOT NULL,
    check_category text NOT NULL,
    table_name text NOT NULL,
    failed_rows bigint NOT NULL,
    status text NOT NULL,
    checked_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT data_quality_results_check_category_check CHECK ((check_category = ANY (ARRAY['Completeness'::text, 'Uniqueness'::text, 'Validity'::text, 'Consistency'::text, 'Referential Integrity'::text, 'Reconciliation'::text]))),
    CONSTRAINT data_quality_results_status_check CHECK ((status = ANY (ARRAY['PASS'::text, 'FAIL'::text])))
);


--
-- Name: data_quality_results_check_id_seq; Type: SEQUENCE; Schema: audit; Owner: -
--

CREATE SEQUENCE audit.data_quality_results_check_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: data_quality_results_check_id_seq; Type: SEQUENCE OWNED BY; Schema: audit; Owner: -
--

ALTER SEQUENCE audit.data_quality_results_check_id_seq OWNED BY audit.data_quality_results.check_id;


--
-- Name: etl_audit_log; Type: TABLE; Schema: audit; Owner: -
--

CREATE TABLE audit.etl_audit_log (
    run_id bigint NOT NULL,
    pipeline_name text NOT NULL,
    source_table text,
    target_table text,
    rows_extracted integer,
    rows_loaded integer,
    rows_rejected integer,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    finished_at timestamp with time zone,
    status text NOT NULL,
    error_message text,
    CONSTRAINT etl_audit_log_status_check CHECK ((status = ANY (ARRAY['RUNNING'::text, 'SUCCESS'::text, 'FAILED'::text])))
);


--
-- Name: etl_audit_log_run_id_seq; Type: SEQUENCE; Schema: audit; Owner: -
--

CREATE SEQUENCE audit.etl_audit_log_run_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: etl_audit_log_run_id_seq; Type: SEQUENCE OWNED BY; Schema: audit; Owner: -
--

ALTER SEQUENCE audit.etl_audit_log_run_id_seq OWNED BY audit.etl_audit_log.run_id;


--
-- Name: rejected_records; Type: TABLE; Schema: audit; Owner: -
--

CREATE TABLE audit.rejected_records (
    rejected_id bigint NOT NULL,
    run_id bigint,
    source_table text NOT NULL,
    record_key text,
    reason text NOT NULL,
    payload jsonb,
    rejected_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: rejected_records_rejected_id_seq; Type: SEQUENCE; Schema: audit; Owner: -
--

CREATE SEQUENCE audit.rejected_records_rejected_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rejected_records_rejected_id_seq; Type: SEQUENCE OWNED BY; Schema: audit; Owner: -
--

ALTER SEQUENCE audit.rejected_records_rejected_id_seq OWNED BY audit.rejected_records.rejected_id;


--
-- Name: accounts; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.accounts (
    account_id character varying(50) NOT NULL,
    customer_id character varying(50) NOT NULL,
    account_type character varying(50) NOT NULL,
    balance_usd numeric(12,2) NOT NULL,
    open_date date NOT NULL
);


--
-- Name: cards; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.cards (
    card_id character varying(50) NOT NULL,
    account_id character varying(50) NOT NULL,
    card_type character varying(50) NOT NULL,
    expiration_date date NOT NULL
);


--
-- Name: customers; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.customers (
    customer_id text,
    first_name text,
    last_name text,
    email text,
    city text,
    credit_score integer,
    created_at text
);


--
-- Name: loans; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.loans (
    loan_id character varying(50) NOT NULL,
    customer_id character varying(50) NOT NULL,
    loan_amount numeric(12,2) NOT NULL,
    interest_rate numeric(5,2) NOT NULL,
    start_date date NOT NULL
);


--
-- Name: merchants; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.merchants (
    merchant_id character varying(50) NOT NULL,
    merchant_name character varying(255) NOT NULL,
    city character varying(100) NOT NULL
);


--
-- Name: transactions; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.transactions (
    transaction_id character varying(50) NOT NULL,
    account_id character varying(50) NOT NULL,
    merchant_id character varying(50) NOT NULL,
    amount_usd numeric(12,2) NOT NULL,
    transaction_date timestamp without time zone NOT NULL
);


--
-- Name: dim_account; Type: TABLE; Schema: warehouse; Owner: -
--

CREATE TABLE warehouse.dim_account (
    account_key bigint NOT NULL,
    account_id character varying(50) NOT NULL,
    customer_key bigint NOT NULL,
    account_type character varying(50) NOT NULL,
    open_date date NOT NULL,
    balance_usd numeric(12,2) NOT NULL,
    account_date_valid boolean NOT NULL
);


--
-- Name: dim_customer; Type: TABLE; Schema: warehouse; Owner: -
--

CREATE TABLE warehouse.dim_customer (
    customer_key bigint NOT NULL,
    customer_id character varying(50) NOT NULL,
    first_name character varying(100) NOT NULL,
    last_name character varying(100) NOT NULL,
    email character varying(255),
    city character varying(100),
    credit_score integer,
    created_date date NOT NULL
);


--
-- Name: fact_loan; Type: TABLE; Schema: warehouse; Owner: -
--

CREATE TABLE warehouse.fact_loan (
    loan_key bigint NOT NULL,
    loan_id character varying(50) NOT NULL,
    customer_key bigint NOT NULL,
    start_date_key integer NOT NULL,
    loan_amount numeric(12,2) NOT NULL,
    interest_rate numeric(5,2) NOT NULL,
    loan_date_valid boolean NOT NULL,
    CONSTRAINT chk_fact_loan_amount_positive CHECK ((loan_amount > (0)::numeric)),
    CONSTRAINT chk_fact_loan_rate_range CHECK (((interest_rate >= (0)::numeric) AND (interest_rate <= (100)::numeric)))
);


--
-- Name: fact_transaction; Type: TABLE; Schema: warehouse; Owner: -
--

CREATE TABLE warehouse.fact_transaction (
    transaction_key bigint NOT NULL,
    transaction_id character varying(50) NOT NULL,
    date_key integer NOT NULL,
    account_key bigint NOT NULL,
    customer_key bigint NOT NULL,
    merchant_key bigint NOT NULL,
    amount_usd numeric(12,2) NOT NULL,
    transaction_date_valid boolean NOT NULL,
    CONSTRAINT chk_fact_txn_amount_nonzero CHECK ((amount_usd <> (0)::numeric))
);


--
-- Name: dim_date; Type: TABLE; Schema: warehouse; Owner: -
--

CREATE TABLE warehouse.dim_date (
    date_key integer NOT NULL,
    full_date date NOT NULL,
    year integer NOT NULL,
    quarter integer NOT NULL,
    month integer NOT NULL,
    month_name character varying(20) NOT NULL,
    week integer NOT NULL,
    day integer NOT NULL,
    day_name character varying(20) NOT NULL
);


--
-- Name: dim_merchant; Type: TABLE; Schema: warehouse; Owner: -
--

CREATE TABLE warehouse.dim_merchant (
    merchant_key bigint NOT NULL,
    merchant_id character varying(50) NOT NULL,
    merchant_name character varying(255) NOT NULL,
    city character varying(100) NOT NULL
);


--
-- Name: accounts; Type: TABLE; Schema: staging; Owner: -
--

CREATE TABLE staging.accounts (
    account_id character varying(50) NOT NULL,
    customer_id character varying(50) NOT NULL,
    account_type character varying(50) NOT NULL,
    balance_usd numeric(12,2) NOT NULL,
    open_date date NOT NULL,
    account_date_valid boolean NOT NULL
);


--
-- Name: cards; Type: TABLE; Schema: staging; Owner: -
--

CREATE TABLE staging.cards (
    card_id character varying(50) NOT NULL,
    account_id character varying(50) NOT NULL,
    card_type character varying(50) NOT NULL,
    expiration_date date NOT NULL,
    card_date_valid boolean NOT NULL
);


--
-- Name: customers; Type: TABLE; Schema: staging; Owner: -
--

CREATE TABLE staging.customers (
    customer_id character varying(50) NOT NULL,
    first_name character varying(100) NOT NULL,
    last_name character varying(100) NOT NULL,
    email character varying(255),
    city character varying(100),
    credit_score integer,
    created_date date,
    created_date_valid boolean DEFAULT false NOT NULL
);


--
-- Name: loans; Type: TABLE; Schema: staging; Owner: -
--

CREATE TABLE staging.loans (
    loan_id character varying(50) NOT NULL,
    customer_id character varying(50) NOT NULL,
    loan_amount numeric(12,2) NOT NULL,
    interest_rate numeric(5,2) NOT NULL,
    start_date date NOT NULL,
    loan_date_valid boolean NOT NULL,
    CONSTRAINT chk_stg_loan_amount_positive CHECK ((loan_amount > (0)::numeric)),
    CONSTRAINT chk_stg_loan_rate_range CHECK (((interest_rate >= (0)::numeric) AND (interest_rate <= (100)::numeric)))
);


--
-- Name: merchants; Type: TABLE; Schema: staging; Owner: -
--

CREATE TABLE staging.merchants (
    merchant_id character varying(50) NOT NULL,
    merchant_name character varying(255) NOT NULL,
    city character varying(100) NOT NULL
);


--
-- Name: transactions; Type: TABLE; Schema: staging; Owner: -
--

CREATE TABLE staging.transactions (
    transaction_id character varying(50) NOT NULL,
    account_id character varying(50) NOT NULL,
    merchant_id character varying(50) NOT NULL,
    amount_usd numeric(12,2) NOT NULL,
    transaction_date timestamp without time zone NOT NULL,
    transaction_date_valid boolean NOT NULL,
    CONSTRAINT chk_stg_txn_amount_nonzero CHECK ((amount_usd <> (0)::numeric))
);


--
-- Name: dim_account_account_key_seq; Type: SEQUENCE; Schema: warehouse; Owner: -
--

CREATE SEQUENCE warehouse.dim_account_account_key_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dim_account_account_key_seq; Type: SEQUENCE OWNED BY; Schema: warehouse; Owner: -
--

ALTER SEQUENCE warehouse.dim_account_account_key_seq OWNED BY warehouse.dim_account.account_key;


--
-- Name: dim_card; Type: TABLE; Schema: warehouse; Owner: -
--

CREATE TABLE warehouse.dim_card (
    card_key bigint NOT NULL,
    card_id character varying(50) NOT NULL,
    account_key bigint NOT NULL,
    card_type character varying(50) NOT NULL,
    expiration_date date NOT NULL
);


--
-- Name: dim_card_card_key_seq; Type: SEQUENCE; Schema: warehouse; Owner: -
--

CREATE SEQUENCE warehouse.dim_card_card_key_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dim_card_card_key_seq; Type: SEQUENCE OWNED BY; Schema: warehouse; Owner: -
--

ALTER SEQUENCE warehouse.dim_card_card_key_seq OWNED BY warehouse.dim_card.card_key;


--
-- Name: dim_customer_customer_key_seq; Type: SEQUENCE; Schema: warehouse; Owner: -
--

CREATE SEQUENCE warehouse.dim_customer_customer_key_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dim_customer_customer_key_seq; Type: SEQUENCE OWNED BY; Schema: warehouse; Owner: -
--

ALTER SEQUENCE warehouse.dim_customer_customer_key_seq OWNED BY warehouse.dim_customer.customer_key;


--
-- Name: dim_merchant_merchant_key_seq; Type: SEQUENCE; Schema: warehouse; Owner: -
--

CREATE SEQUENCE warehouse.dim_merchant_merchant_key_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dim_merchant_merchant_key_seq; Type: SEQUENCE OWNED BY; Schema: warehouse; Owner: -
--

ALTER SEQUENCE warehouse.dim_merchant_merchant_key_seq OWNED BY warehouse.dim_merchant.merchant_key;


--
-- Name: fact_loan_loan_key_seq; Type: SEQUENCE; Schema: warehouse; Owner: -
--

CREATE SEQUENCE warehouse.fact_loan_loan_key_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: fact_loan_loan_key_seq; Type: SEQUENCE OWNED BY; Schema: warehouse; Owner: -
--

ALTER SEQUENCE warehouse.fact_loan_loan_key_seq OWNED BY warehouse.fact_loan.loan_key;


--
-- Name: fact_transaction_transaction_key_seq; Type: SEQUENCE; Schema: warehouse; Owner: -
--

CREATE SEQUENCE warehouse.fact_transaction_transaction_key_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: fact_transaction_transaction_key_seq; Type: SEQUENCE OWNED BY; Schema: warehouse; Owner: -
--

ALTER SEQUENCE warehouse.fact_transaction_transaction_key_seq OWNED BY warehouse.fact_transaction.transaction_key;


--
-- Name: data_quality_results check_id; Type: DEFAULT; Schema: audit; Owner: -
--

ALTER TABLE ONLY audit.data_quality_results ALTER COLUMN check_id SET DEFAULT nextval('audit.data_quality_results_check_id_seq'::regclass);


--
-- Name: etl_audit_log run_id; Type: DEFAULT; Schema: audit; Owner: -
--

ALTER TABLE ONLY audit.etl_audit_log ALTER COLUMN run_id SET DEFAULT nextval('audit.etl_audit_log_run_id_seq'::regclass);


--
-- Name: rejected_records rejected_id; Type: DEFAULT; Schema: audit; Owner: -
--

ALTER TABLE ONLY audit.rejected_records ALTER COLUMN rejected_id SET DEFAULT nextval('audit.rejected_records_rejected_id_seq'::regclass);


--
-- Name: dim_account account_key; Type: DEFAULT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_account ALTER COLUMN account_key SET DEFAULT nextval('warehouse.dim_account_account_key_seq'::regclass);


--
-- Name: dim_card card_key; Type: DEFAULT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_card ALTER COLUMN card_key SET DEFAULT nextval('warehouse.dim_card_card_key_seq'::regclass);


--
-- Name: dim_customer customer_key; Type: DEFAULT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_customer ALTER COLUMN customer_key SET DEFAULT nextval('warehouse.dim_customer_customer_key_seq'::regclass);


--
-- Name: dim_merchant merchant_key; Type: DEFAULT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_merchant ALTER COLUMN merchant_key SET DEFAULT nextval('warehouse.dim_merchant_merchant_key_seq'::regclass);


--
-- Name: fact_loan loan_key; Type: DEFAULT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.fact_loan ALTER COLUMN loan_key SET DEFAULT nextval('warehouse.fact_loan_loan_key_seq'::regclass);


--
-- Name: fact_transaction transaction_key; Type: DEFAULT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.fact_transaction ALTER COLUMN transaction_key SET DEFAULT nextval('warehouse.fact_transaction_transaction_key_seq'::regclass);


--
-- Name: data_quality_results data_quality_results_pkey; Type: CONSTRAINT; Schema: audit; Owner: -
--

ALTER TABLE ONLY audit.data_quality_results
    ADD CONSTRAINT data_quality_results_pkey PRIMARY KEY (check_id);


--
-- Name: etl_audit_log etl_audit_log_pkey; Type: CONSTRAINT; Schema: audit; Owner: -
--

ALTER TABLE ONLY audit.etl_audit_log
    ADD CONSTRAINT etl_audit_log_pkey PRIMARY KEY (run_id);


--
-- Name: rejected_records rejected_records_pkey; Type: CONSTRAINT; Schema: audit; Owner: -
--

ALTER TABLE ONLY audit.rejected_records
    ADD CONSTRAINT rejected_records_pkey PRIMARY KEY (rejected_id);


--
-- Name: accounts accounts_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.accounts
    ADD CONSTRAINT accounts_pkey PRIMARY KEY (account_id);


--
-- Name: cards cards_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.cards
    ADD CONSTRAINT cards_pkey PRIMARY KEY (card_id);


--
-- Name: loans loans_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.loans
    ADD CONSTRAINT loans_pkey PRIMARY KEY (loan_id);


--
-- Name: merchants merchants_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.merchants
    ADD CONSTRAINT merchants_pkey PRIMARY KEY (merchant_id);


--
-- Name: transactions transactions_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.transactions
    ADD CONSTRAINT transactions_pkey PRIMARY KEY (transaction_id);


--
-- Name: accounts accounts_pkey; Type: CONSTRAINT; Schema: staging; Owner: -
--

ALTER TABLE ONLY staging.accounts
    ADD CONSTRAINT accounts_pkey PRIMARY KEY (account_id);


--
-- Name: cards cards_pkey; Type: CONSTRAINT; Schema: staging; Owner: -
--

ALTER TABLE ONLY staging.cards
    ADD CONSTRAINT cards_pkey PRIMARY KEY (card_id);


--
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: staging; Owner: -
--

ALTER TABLE ONLY staging.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (customer_id);


--
-- Name: loans loans_pkey; Type: CONSTRAINT; Schema: staging; Owner: -
--

ALTER TABLE ONLY staging.loans
    ADD CONSTRAINT loans_pkey PRIMARY KEY (loan_id);


--
-- Name: merchants merchants_pkey; Type: CONSTRAINT; Schema: staging; Owner: -
--

ALTER TABLE ONLY staging.merchants
    ADD CONSTRAINT merchants_pkey PRIMARY KEY (merchant_id);


--
-- Name: transactions transactions_pkey; Type: CONSTRAINT; Schema: staging; Owner: -
--

ALTER TABLE ONLY staging.transactions
    ADD CONSTRAINT transactions_pkey PRIMARY KEY (transaction_id);


--
-- Name: dim_account dim_account_account_id_key; Type: CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_account
    ADD CONSTRAINT dim_account_account_id_key UNIQUE (account_id);


--
-- Name: dim_account dim_account_pkey; Type: CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_account
    ADD CONSTRAINT dim_account_pkey PRIMARY KEY (account_key);


--
-- Name: dim_card dim_card_card_id_key; Type: CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_card
    ADD CONSTRAINT dim_card_card_id_key UNIQUE (card_id);


--
-- Name: dim_card dim_card_pkey; Type: CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_card
    ADD CONSTRAINT dim_card_pkey PRIMARY KEY (card_key);


--
-- Name: dim_customer dim_customer_customer_id_key; Type: CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_customer
    ADD CONSTRAINT dim_customer_customer_id_key UNIQUE (customer_id);


--
-- Name: dim_customer dim_customer_pkey; Type: CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_customer
    ADD CONSTRAINT dim_customer_pkey PRIMARY KEY (customer_key);


--
-- Name: dim_date dim_date_full_date_key; Type: CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_date
    ADD CONSTRAINT dim_date_full_date_key UNIQUE (full_date);


--
-- Name: dim_date dim_date_pkey; Type: CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_date
    ADD CONSTRAINT dim_date_pkey PRIMARY KEY (date_key);


--
-- Name: dim_merchant dim_merchant_merchant_id_key; Type: CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_merchant
    ADD CONSTRAINT dim_merchant_merchant_id_key UNIQUE (merchant_id);


--
-- Name: dim_merchant dim_merchant_pkey; Type: CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_merchant
    ADD CONSTRAINT dim_merchant_pkey PRIMARY KEY (merchant_key);


--
-- Name: fact_loan fact_loan_loan_id_key; Type: CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.fact_loan
    ADD CONSTRAINT fact_loan_loan_id_key UNIQUE (loan_id);


--
-- Name: fact_loan fact_loan_pkey; Type: CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.fact_loan
    ADD CONSTRAINT fact_loan_pkey PRIMARY KEY (loan_key);


--
-- Name: fact_transaction fact_transaction_pkey; Type: CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.fact_transaction
    ADD CONSTRAINT fact_transaction_pkey PRIMARY KEY (transaction_key);


--
-- Name: fact_transaction fact_transaction_transaction_id_key; Type: CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.fact_transaction
    ADD CONSTRAINT fact_transaction_transaction_id_key UNIQUE (transaction_id);


--
-- Name: idx_fact_txn_date_cover; Type: INDEX; Schema: warehouse; Owner: -
--

CREATE INDEX idx_fact_txn_date_cover ON warehouse.fact_transaction USING btree (date_key) INCLUDE (customer_key, amount_usd);


--
-- Name: data_quality_results data_quality_results_run_id_fkey; Type: FK CONSTRAINT; Schema: audit; Owner: -
--

ALTER TABLE ONLY audit.data_quality_results
    ADD CONSTRAINT data_quality_results_run_id_fkey FOREIGN KEY (run_id) REFERENCES audit.etl_audit_log(run_id);


--
-- Name: rejected_records rejected_records_run_id_fkey; Type: FK CONSTRAINT; Schema: audit; Owner: -
--

ALTER TABLE ONLY audit.rejected_records
    ADD CONSTRAINT rejected_records_run_id_fkey FOREIGN KEY (run_id) REFERENCES audit.etl_audit_log(run_id);


--
-- Name: dim_account fk_dim_account_customer; Type: FK CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_account
    ADD CONSTRAINT fk_dim_account_customer FOREIGN KEY (customer_key) REFERENCES warehouse.dim_customer(customer_key);


--
-- Name: dim_card fk_dim_card_account; Type: FK CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_card
    ADD CONSTRAINT fk_dim_card_account FOREIGN KEY (account_key) REFERENCES warehouse.dim_account(account_key);


--
-- Name: fact_loan fk_fact_loan_customer; Type: FK CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.fact_loan
    ADD CONSTRAINT fk_fact_loan_customer FOREIGN KEY (customer_key) REFERENCES warehouse.dim_customer(customer_key);


--
-- Name: fact_loan fk_fact_loan_date; Type: FK CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.fact_loan
    ADD CONSTRAINT fk_fact_loan_date FOREIGN KEY (start_date_key) REFERENCES warehouse.dim_date(date_key);


--
-- Name: fact_transaction fk_fact_transaction_account; Type: FK CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.fact_transaction
    ADD CONSTRAINT fk_fact_transaction_account FOREIGN KEY (account_key) REFERENCES warehouse.dim_account(account_key);


--
-- Name: fact_transaction fk_fact_transaction_customer; Type: FK CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.fact_transaction
    ADD CONSTRAINT fk_fact_transaction_customer FOREIGN KEY (customer_key) REFERENCES warehouse.dim_customer(customer_key);


--
-- Name: fact_transaction fk_fact_transaction_date; Type: FK CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.fact_transaction
    ADD CONSTRAINT fk_fact_transaction_date FOREIGN KEY (date_key) REFERENCES warehouse.dim_date(date_key);


--
-- Name: fact_transaction fk_fact_transaction_merchant; Type: FK CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.fact_transaction
    ADD CONSTRAINT fk_fact_transaction_merchant FOREIGN KEY (merchant_key) REFERENCES warehouse.dim_merchant(merchant_key);


--
-- PostgreSQL database dump complete
--


