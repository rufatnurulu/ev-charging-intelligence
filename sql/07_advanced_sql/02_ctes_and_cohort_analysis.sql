-- Advanced SQL: CTEs and User Cohort Analysis

-- 1. First charging month for each user.
WITH user_first_session AS (
    SELECT
        user_id,
        DATE_TRUNC('month', MIN(started_at))::date AS cohort_month
    FROM analytics.sessions
    WHERE user_id IS NOT NULL
    GROUP BY user_id
),
user_activity AS (
    SELECT DISTINCT
        user_id,
        DATE_TRUNC('month', started_at)::date AS activity_month
    FROM analytics.sessions
    WHERE user_id IS NOT NULL
)
SELECT
    f.cohort_month,
    a.activity_month,
    COUNT(DISTINCT a.user_id) AS active_users
FROM user_first_session f
JOIN user_activity a
    ON f.user_id = a.user_id
GROUP BY f.cohort_month, a.activity_month
ORDER BY f.cohort_month, a.activity_month;

-- 2. Identify each station's contribution to total energy.
WITH station_energy AS (
    SELECT
        station_name,
        SUM(energy_kwh) AS total_energy
    FROM analytics.sessions
    GROUP BY station_name
)
SELECT
    station_name,
    ROUND(total_energy, 2) AS total_energy_kwh,
    ROUND(
        100.0 * total_energy / NULLIF(SUM(total_energy) OVER (), 0),
        2
    ) AS energy_share_pct
FROM station_energy
ORDER BY total_energy DESC;
