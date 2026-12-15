-- Query Optimization: Baseline and execution plan

-- 1. Inspect the execution plan for station-level aggregation.
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    station_name,
    COUNT(*) AS sessions,
    SUM(energy_kwh) AS total_energy_kwh
FROM analytics.sessions
GROUP BY station_name
ORDER BY total_energy_kwh DESC;

-- 2. Inspect the execution plan for date filtering.
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    DATE_TRUNC('month', started_at)::date AS month,
    COUNT(*) AS sessions
FROM analytics.sessions
WHERE started_at >= TIMESTAMP '2019-01-01'
  AND started_at < TIMESTAMP '2021-01-01'
GROUP BY 1
ORDER BY 1;
