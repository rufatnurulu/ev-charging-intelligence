-- Dashboard KPI Summary
CREATE OR REPLACE VIEW analytics.kpi_summary AS
SELECT
    COUNT(*) AS total_sessions,
    COUNT(DISTINCT station_name) AS total_stations,
    COUNT(DISTINCT user_id) AS total_users,
    ROUND(SUM(energy_kwh), 2) AS total_energy_kwh,
    ROUND(SUM(fee), 2) AS total_fees,
    ROUND(AVG(energy_kwh), 2) AS avg_energy_per_session,
    ROUND(AVG(total_hours)::numeric, 2) AS avg_session_hours,
    ROUND(SUM(idle_minutes) / 60.0, 2) AS total_idle_hours,
    ROUND(AVG(idle_minutes)::numeric, 2) AS avg_idle_minutes
FROM analytics.sessions
WHERE NOT is_over_24h;
