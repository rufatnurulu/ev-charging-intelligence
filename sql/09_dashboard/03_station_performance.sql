-- Station Performance for Power BI
CREATE OR REPLACE VIEW analytics.station_performance AS
SELECT
    station_name,
    COUNT(*) AS total_sessions,
    COUNT(DISTINCT user_id) AS unique_users,
    ROUND(SUM(energy_kwh), 2) AS total_energy_kwh,
    ROUND(SUM(fee), 2) AS total_fees,
    ROUND(AVG(energy_kwh), 2) AS avg_energy_per_session,
    ROUND(AVG(idle_minutes)::numeric, 2) AS avg_idle_minutes,
    ROUND(SUM(idle_minutes) / 60.0, 2) AS total_idle_hours,
    DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) AS session_rank,
    DENSE_RANK() OVER (ORDER BY SUM(energy_kwh) DESC) AS energy_rank
FROM analytics.sessions
WHERE NOT is_over_24h
GROUP BY station_name;
