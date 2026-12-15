-- Monthly Trends for Power BI
CREATE OR REPLACE VIEW analytics.monthly_trends AS
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', started_at)::date AS month,
        COUNT(*) AS total_sessions,
        ROUND(SUM(energy_kwh), 2) AS total_energy_kwh,
        ROUND(SUM(fee), 2) AS total_fees,
        ROUND(SUM(idle_minutes) / 60.0, 2) AS idle_hours,
        ROUND(AVG(energy_kwh), 2) AS avg_energy_per_session
    FROM analytics.sessions
    WHERE NOT is_over_24h
    GROUP BY 1
)
SELECT
    month,
    total_sessions,
    total_energy_kwh,
    total_fees,
    idle_hours,
    avg_energy_per_session,
    LAG(total_sessions) OVER (ORDER BY month) AS previous_month_sessions,
    total_sessions - LAG(total_sessions) OVER (ORDER BY month) AS session_change,
    ROUND(
        100.0 * (total_sessions - LAG(total_sessions) OVER (ORDER BY month))
        / NULLIF(LAG(total_sessions) OVER (ORDER BY month), 0),
        2
    ) AS session_growth_pct
FROM monthly;
