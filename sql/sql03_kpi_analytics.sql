-- ============================================================
-- 1. Executive Headline KPIs (Overall Churn & Deposit Risk)
-- ============================================================
SELECT
    COUNT(*)                                                                  AS total_customers,
    SUM(CASE WHEN exited THEN 1 ELSE 0 END)                                   AS churned_customers,
    ROUND(100.0 * SUM(CASE WHEN exited THEN 1 ELSE 0 END) / COUNT(*), 2)      AS churn_rate_pct,
    ROUND(SUM(account_balance), 2)                                            AS total_deposits,
    ROUND(SUM(at_risk_balance), 2)                                            AS lost_deposit_balance,
    ROUND(100.0 * SUM(at_risk_balance) / NULLIF(SUM(account_balance), 0), 2)  AS pct_deposits_lost
FROM fact_account_snapshot;

-- ============================================================
-- 2. Churn Rate & Deposit Loss by Market (Geography)
-- ============================================================
SELECT
    g.country_name,
    COUNT(*)                                                                  AS customers,
    SUM(CASE WHEN f.exited THEN 1 ELSE 0 END)                                 AS churned,
    ROUND(100.0 * SUM(CASE WHEN f.exited THEN 1 ELSE 0 END) / COUNT(*), 2)    AS churn_rate_pct,
    ROUND(SUM(f.at_risk_balance), 2)                                          AS lost_balance,
    RANK() OVER (
        ORDER BY SUM(CASE WHEN f.exited THEN 1 ELSE 0 END)::NUMERIC / COUNT(*) DESC
    )                                                                         AS churn_risk_rank
FROM fact_account_snapshot f
JOIN dim_customer c   ON f.customer_id = c.customer_id
JOIN dim_geography g  ON c.geography_id = g.geography_id
GROUP BY g.country_name
ORDER BY churn_rate_pct DESC;

-- ============================================================
-- 3. Churn by Product Holding Tier (Cross-Sell Impact)
-- ============================================================
SELECT
    p.product_tier,
    p.num_of_products,
    COUNT(*)                                                                  AS customers,
    ROUND(100.0 * SUM(CASE WHEN f.exited THEN 1 ELSE 0 END) / COUNT(*), 2)    AS churn_rate_pct,
    ROUND(AVG(f.account_balance), 2)                                          AS avg_balance,
    ROUND(SUM(f.at_risk_balance), 2)                                          AS lost_balance
FROM fact_account_snapshot f
JOIN dim_product_profile p ON f.profile_id = p.profile_id
GROUP BY p.product_tier, p.num_of_products
ORDER BY p.num_of_products;

-- ============================================================
-- 4. High-Risk Segment Matrix (Age Group x Activity Status)
-- ============================================================
WITH segment_stats AS (
    SELECT
        c.age_group,
        CASE WHEN f.is_active_member THEN 'Active' ELSE 'Inactive' END        AS activity_status,
        COUNT(*)                                                              AS customers,
        SUM(CASE WHEN f.exited THEN 1 ELSE 0 END)                             AS churned,
        SUM(f.at_risk_balance)                                                AS lost_balance
    FROM fact_account_snapshot f
    JOIN dim_customer c ON f.customer_id = c.customer_id
    GROUP BY c.age_group, f.is_active_member
)
SELECT
    age_group,
    activity_status,
    customers,
    churned,
    ROUND(100.0 * churned / customers, 2)                                     AS churn_rate_pct,
    ROUND(lost_balance, 2)                                                    AS lost_balance
FROM segment_stats
ORDER BY churn_rate_pct DESC;