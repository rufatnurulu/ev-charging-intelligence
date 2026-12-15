-- Advanced SQL: Window Functions
-- Analyze station performance over time.

-- 1. Rank stations by total energy delivered.
SELECT
    station_name,
    SUM(energy_kwh) AS total_energy_kwh,
    RANK() OVER (ORDER BY SUM(energy_kwh) DESC) AS energy_rank
FROM analytics.sessions
GROUP BY station_name
ORDER BY energy_rank;

-- 2. Monthly sessions and month-over-month change.
WITH monthly_sessions AS (
    SELECT
        DATE_TRUNC('month', started_at)::date AS month,
        COUNT(*) AS sessions
    FROM analytics.sessions
    GROUP BY 1
)
SELECT
    month,
    sessions,
    LAG(sessions) OVER (ORDER BY month) AS previous_month,
    sessions - LAG(sessions) OVER (ORDER BY month) AS session_change,
    ROUND(
        100.0 * (sessions - LAG(sessions) OVER (ORDER BY month))
        / NULLIF(LAG(sessions) OVER (ORDER BY month), 0), 2
    ) AS growth_pct
FROM monthly_sessions
ORDER BY month;

-- 3. Running total of energy consumption by month.
WITH monthly_energy AS (
    SELECT
        DATE_TRUNC('month', started_at)::date AS month,
        SUM(energy_kwh) AS energy_kwh
    FROM analytics.sessions
    GROUP BY 1
)
SELECT
    month,
    energy_kwh,
    SUM(energy_kwh) OVER (
        ORDER BY month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_energy_kwh
FROM monthly_energy
ORDER BY month;
