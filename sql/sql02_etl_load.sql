-- Clear warehouse tables before reloading (safe to re-run anytime)
TRUNCATE TABLE fact_account_snapshot, dim_customer, dim_product_profile, dim_geography
RESTART IDENTITY CASCADE;

-- 1. Load Geography Dimension
INSERT INTO dim_geography (country_name)
SELECT DISTINCT TRIM(geography)
FROM stg_bank_churn
WHERE geography IS NOT NULL
ORDER BY TRIM(geography);

-- 2. Load Product Profile Dimension
INSERT INTO dim_product_profile (num_of_products, has_cr_card, product_tier)
SELECT DISTINCT
    num_of_products,
    (has_cr_card = 1) AS has_cr_card,
    CASE
        WHEN num_of_products = 1 THEN 'Single Product'
        WHEN num_of_products = 2 THEN 'Multi-Product'
        ELSE 'High-Depth'
    END AS product_tier
FROM stg_bank_churn
ORDER BY num_of_products, has_cr_card;

-- 3. Load Customer Dimension (with age groups & credit tiers)
INSERT INTO dim_customer (
    customer_id, surname, gender, age, age_group,
    credit_score, credit_tier, estimated_salary, geography_id
)
SELECT
    s.customer_id,
    TRIM(s.surname),
    TRIM(s.gender),
    s.age,
    CASE
        WHEN s.age < 30 THEN '18-29'
        WHEN s.age BETWEEN 30 AND 44 THEN '30-44'
        WHEN s.age BETWEEN 45 AND 59 THEN '45-59'
        ELSE '60+'
    END AS age_group,
    s.credit_score,
    CASE
        WHEN s.credit_score < 580 THEN 'Low'
        WHEN s.credit_score BETWEEN 580 AND 669 THEN 'Fair'
        WHEN s.credit_score BETWEEN 670 AND 739 THEN 'Good'
        ELSE 'Excellent'
    END AS credit_tier,
    s.estimated_salary,
    g.geography_id
FROM stg_bank_churn s
JOIN dim_geography g
    ON TRIM(s.geography) = g.country_name;

-- 4. Load Fact Table (Account Snapshot & At-Risk Balance)
INSERT INTO fact_account_snapshot (
    customer_id, profile_id, tenure_years, account_balance,
    is_active_member, exited, at_risk_balance
)
SELECT
    s.customer_id,
    p.profile_id,
    s.tenure,
    s.balance,
    (s.is_active_member = 1) AS is_active_member,
    (s.exited = 1) AS exited,
    CASE WHEN s.exited = 1 THEN s.balance ELSE 0 END AS at_risk_balance
FROM stg_bank_churn s
JOIN dim_product_profile p
    ON s.num_of_products = p.num_of_products
   AND (s.has_cr_card = 1) = p.has_cr_card;