-- Verify the 24-hour eligibility counts used by the dashboard.
-- Expected: 259411 cleaned, 22 over 24h, 4 over 100h, 259389 eligible.
-- The >100h count is a subset of the >24h count.

SELECT
    COUNT(*) AS cleaned_sessions,
    COUNT(*) FILTER (
        WHERE total_duration > INTERVAL '24 hours'
    ) AS sessions_over_24h,
    COUNT(*) FILTER (
        WHERE total_duration > INTERVAL '100 hours'
    ) AS sessions_over_100h,
    COUNT(*) FILTER (
        WHERE total_duration <= INTERVAL '24 hours'
    ) AS eligible_sessions,
    (
        SELECT SUM(total_sessions)
        FROM analytics.kpi_summary
    ) AS dashboard_kpi_sessions
FROM staging.charging_sessions;
