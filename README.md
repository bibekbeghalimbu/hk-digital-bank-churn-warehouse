# Digital Bank Customer Churn — Data Warehouse & Executive Dashboard

An end-to-end FinTech analytics project built to diagnose customer attrition and quantify at-risk deposit balances using a **PostgreSQL star-schema data warehouse** and an interactive **Power BI executive dashboard**.

![Dashboard Preview]("D:\hk-digital-bank-churn-warehouse\images\imagesdashboard_overview.png")

---

## Project Overview

Customer retention is a primary profitability driver for digital banks. Using the **Bank Customer Churn** dataset (10,000 customer records), this project transforms raw flat-file data into a normalized analytical warehouse and surfaces actionable retention insights for executive stakeholders.

### Key Business Questions Answered
* What is the overall customer churn rate and total lost deposit exposure?
* Which geographic markets experience disproportionately high attrition?
* How does product depth (number of products held) correlate with churn?
* Which age and activity segments represent the highest financial risk?

---

## Architecture & Tech Stack

| Layer | Tool / Technology | Purpose |
| :--- | :--- | :--- |
| **Database & ETL** | PostgreSQL (Local) | DDL schema creation, data transformation, and star-schema loading |
| **Data Modeling** | Star Schema | Optimized analytical querying across 1 fact table and 3 dimensions |
| **BI & Analytics** | Power BI Desktop | Semantic modeling, DAX KPI engineering, and interactive visualization |
| **Source Data** | Kaggle Bank Customer Churn | 10,000 retail banking customer snapshot records |

### Star-Schema Data Model
* **Fact Table:** `fact_account_snapshot` (`snapshot_id`, `customer_id`, `profile_id`, `account_balance`, `at_risk_balance`, `tenure_years`, `is_active_member`, `exited`)
* **Dimension Tables:**
  * `dim_customer` (demographics including `age_group`, `gender`, `estimated_salary`)
  * `dim_geography` (`geography_id`, `country_name`)
  * `dim_product_profile` (`profile_id`, `product_tier`, `num_of_products`, `has_cr_card`)

---

## Core DAX Measures

All executive KPIs are dynamically calculated directly within Power BI:

```dax
Total Customers = COUNTROWS('public fact_account_snapshot')

Churned Customers = 
CALCULATE(
    COUNTROWS('public fact_account_snapshot'), 
    'public fact_account_snapshot'[exited] = TRUE()
)

Churn Rate % = DIVIDE([Churned Customers], [Total Customers], 0)

Lost Deposit Balance = SUM('public fact_account_snapshot'[at_risk_balance])
