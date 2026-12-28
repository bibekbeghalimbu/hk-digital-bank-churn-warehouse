-- Clean reset so the script can be re-run safely anytime
DROP TABLE IF EXISTS fact_account_snapshot CASCADE;
DROP TABLE IF EXISTS dim_customer CASCADE;
DROP TABLE IF EXISTS dim_product_profile CASCADE;
DROP TABLE IF EXISTS dim_geography CASCADE;
DROP TABLE IF EXISTS stg_bank_churn CASCADE;

-- 1. Staging table matching the raw Kaggle CSV columns
CREATE TABLE stg_bank_churn (
    row_number         INT,
    customer_id        INT,
    surname            VARCHAR(100),
    credit_score       INT,
    geography          VARCHAR(50),
    gender             VARCHAR(20),
    age                INT,
    tenure             INT,
    balance            NUMERIC(14, 2),
    num_of_products    INT,
    has_cr_card        SMALLINT,
    is_active_member   SMALLINT,
    estimated_salary   NUMERIC(14, 2),
    exited             SMALLINT
);

-- 2. Dimension: Geography / Market
CREATE TABLE dim_geography (
    geography_id   SERIAL PRIMARY KEY,
    country_name   VARCHAR(50) UNIQUE NOT NULL
);

-- 3. Dimension: Customer Demographics & Credit Tier
CREATE TABLE dim_customer (
    customer_id       INT PRIMARY KEY,
    surname           VARCHAR(100),
    gender            VARCHAR(20),
    age               INT,
    age_group         VARCHAR(20),
    credit_score      INT,
    credit_tier       VARCHAR(20),
    estimated_salary  NUMERIC(14, 2),
    geography_id      INT REFERENCES dim_geography(geography_id)
);

-- 4. Dimension: Product Holding Profile
CREATE TABLE dim_product_profile (
    profile_id        SERIAL PRIMARY KEY,
    num_of_products   INT NOT NULL,
    has_cr_card       BOOLEAN NOT NULL,
    product_tier      VARCHAR(30),
    UNIQUE (num_of_products, has_cr_card)
);

-- 5. Fact Table: Account Snapshot & Churn Outcome
CREATE TABLE fact_account_snapshot (
    snapshot_id       SERIAL PRIMARY KEY,
    customer_id       INT NOT NULL REFERENCES dim_customer(customer_id),
    profile_id        INT NOT NULL REFERENCES dim_product_profile(profile_id),
    tenure_years      INT,
    account_balance   NUMERIC(14, 2),
    is_active_member  BOOLEAN,
    exited            BOOLEAN,
    at_risk_balance   NUMERIC(14, 2)
);

-- Indexes to speed up BI & analytical queries
CREATE INDEX idx_fact_customer ON fact_account_snapshot(customer_id);
CREATE INDEX idx_fact_profile  ON fact_account_snapshot(profile_id);
CREATE INDEX idx_fact_exited   ON fact_account_snapshot(exited);