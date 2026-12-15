-- 1. Idle fee scenarios (sessions over 24h excluded)
SELECT free_minutes,
       COUNT(*) FILTER (WHERE idle_minutes > free_minutes) AS affected_sessions,
       ROUND(100.0 * COUNT(*) FILTER (WHERE idle_minutes > free_minutes) / COUNT(*), 1) AS affected_pct,
       ROUND(SUM(GREATEST(idle_minutes - free_minutes, 0)) / 60) AS excess_idle_hours
FROM analytics.sessions
CROSS JOIN (VALUES (15), (30), (60), (120)) AS v(free_minutes)
WHERE NOT is_over_24h
GROUP BY free_minutes
ORDER BY free_minutes;

-- 2. Station occupancy (approximate: based on first and last session dates)
SELECT station_name,
       COUNT(*) AS sessions,
       COUNT(DISTINCT port_number) AS ports,
       ROUND(SUM(energy_kwh)) AS energy_kwh,
       ROUND(100 * SUM(total_hours) / (COUNT(DISTINCT port_number) * 24 * (MAX(started_at::date) - MIN(started_at::date) + 1)), 1) AS occupancy_pct
FROM analytics.sessions
WHERE NOT is_over_24h
GROUP BY station_name
ORDER BY occupancy_pct DESC;

-- 3. Demand by hour
SELECT start_hour, COUNT(*) AS sessions
FROM analytics.sessions
GROUP BY start_hour
ORDER BY start_hour;

-- 4. Yearly trend
SELECT EXTRACT(YEAR FROM started_at) AS year,
       COUNT(*) AS sessions,
       ROUND(SUM(energy_kwh)) AS energy_kwh,
       ROUND(SUM(fee), 2) AS total_fee,
       COUNT(*) - LAG(COUNT(*)) OVER (ORDER BY EXTRACT(YEAR FROM started_at)) AS session_change
FROM analytics.sessions
GROUP BY EXTRACT(YEAR FROM started_at)
ORDER BY year;
