-- Validation: How many transactions occur before the user's signup_date?
SELECT
    COUNT(*) AS pre_signup_txns,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM transactions), 2) AS pct_of_total
FROM transactions AS t
JOIN users AS u ON t.user_id = u.user_id
WHERE t.txn_date < u.signup_date;

-- Question a: What are the overall platform totals (users, transactions, and GMV)?
SELECT
    (SELECT COUNT(*) FROM users) AS total_users,
    COUNT(t.txn_id) AS total_transactions,
    ROUND(SUM(t.amount), 2) AS total_gmv_kes
FROM transactions AS t;

-- Question b: What is the monthly trend of transactions and GMV?
SELECT
    SUBSTR(txn_date, 1, 7) AS txn_month,
    COUNT(txn_id) AS txn_count,
    ROUND(SUM(amount), 2) AS gmv_kes
FROM transactions
GROUP BY txn_month
ORDER BY txn_month;

-- Question c: How do products compare in transaction count, GMV, and average ticket size?
SELECT
    product,
    COUNT(txn_id) AS txn_count,
    ROUND(SUM(amount), 2) AS gmv_kes,
    ROUND(AVG(amount), 2) AS avg_ticket_kes
FROM transactions
GROUP BY product
ORDER BY gmv_kes DESC;

-- Question d: Which counties generate the most active users and GMV?
SELECT
    u.county,
    COUNT(DISTINCT t.user_id) AS active_users,
    COUNT(t.txn_id) AS txn_count,
    ROUND(SUM(t.amount), 2) AS gmv_kes
FROM users AS u
LEFT JOIN transactions AS t ON u.user_id = t.user_id
GROUP BY u.county
ORDER BY gmv_kes DESC;

-- Question e: Which acquisition channels bring in the most users and highest GMV?
SELECT
    u.acquisition_channel,
    COUNT(DISTINCT u.user_id) AS total_users,
    ROUND(COALESCE(SUM(t.amount), 0), 2) AS gmv_kes
FROM users AS u
LEFT JOIN transactions AS t ON u.user_id = t.user_id
GROUP BY u.acquisition_channel
ORDER BY gmv_kes DESC;

-- Question f: Who are the top 10 users by total transaction volume?
SELECT
    u.user_id,
    u.county,
    u.acquisition_channel,
    COUNT(t.txn_id) AS txn_count,
    ROUND(SUM(t.amount), 2) AS total_gmv_kes
FROM users AS u
JOIN transactions AS t ON u.user_id = t.user_id
GROUP BY u.user_id, u.county, u.acquisition_channel
ORDER BY total_gmv_kes DESC
LIMIT 10;

-- Question g: Segment users by transaction frequency using a CTE and CASE WHEN.
WITH user_activity AS (
    SELECT
        u.user_id,
        COUNT(t.txn_id) AS txn_count,
        COALESCE(SUM(t.amount), 0) AS total_gmv
    FROM users AS u
    LEFT JOIN transactions AS t ON u.user_id = t.user_id
    GROUP BY u.user_id
),
segmented AS (
    SELECT
        user_id,
        txn_count,
        total_gmv,
        CASE
            WHEN txn_count = 0 THEN '0 txns (Inactive)'
            WHEN txn_count BETWEEN 1 AND 2 THEN '1-2 txns (Low)'
            WHEN txn_count BETWEEN 3 AND 5 THEN '3-5 txns (Medium)'
            ELSE '6+ txns (High)'
        END AS frequency_segment
    FROM user_activity
)
SELECT
    frequency_segment,
    COUNT(user_id) AS user_count,
    ROUND(AVG(total_gmv), 2) AS avg_gmv_kes
FROM segmented
GROUP BY frequency_segment
ORDER BY avg_gmv_kes DESC;

-- Question h: Calculate month-over-month GMV growth percentage using a CTE and LAG.
WITH monthly_gmv AS (
    SELECT
        SUBSTR(txn_date, 1, 7) AS txn_month,
        SUM(amount) AS gmv_kes
    FROM transactions
    GROUP BY txn_month
)
SELECT
    txn_month,
    ROUND(gmv_kes, 2) AS gmv_kes,
    ROUND(LAG(gmv_kes) OVER (ORDER BY txn_month), 2) AS prev_month_gmv,
    ROUND(
        (gmv_kes - LAG(gmv_kes) OVER (ORDER BY txn_month)) * 100.0
        / LAG(gmv_kes) OVER (ORDER BY txn_month),
        2
    ) AS mom_growth_pct
FROM monthly_gmv
ORDER BY txn_month;
