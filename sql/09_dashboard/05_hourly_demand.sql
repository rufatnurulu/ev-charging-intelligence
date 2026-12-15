-- Hourly Charging Demand for Power BI
CREATE OR REPLACE VIEW analytics.hourly_demand AS
SELECT
    start_hour,
    COUNT(*) AS total_sessions,
    COUNT(DISTINCT user_id) AS unique_users,
    ROUND(SUM(energy_kwh), 2) AS total_energy_kwh,
    ROUND(AVG(energy_kwh), 2) AS avg_energy_per_session,
    ROUND(AVG(idle_minutes)::numeric, 2) AS avg_idle_minutes
FROM analytics.sessions
WHERE NOT is_over_24h
GROUP BY start_hour
ORDER BY start_hour;
