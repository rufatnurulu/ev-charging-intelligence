-- Project: EV Charging Intelligence
-- Purpose: Understand the raw dataset before cleaning.
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT station_name) AS distinct_station_names,
    COUNT(DISTINCT plug_in_event_id) AS distinct_event_ids,
    COUNT(*) FILTER (
        WHERE NULLIF(BTRIM(station_name), '') IS NULL
    ) AS missing_station_name_rows,
    COUNT(*) FILTER (
        WHERE NULLIF(BTRIM(start_date), '') IS NULL
    ) AS missing_start_date_rows
FROM raw.charging_sessions;
-- Check the date values as text. Do not cast yet.
SELECT
    start_date,
    COUNT(*) AS row_count
FROM raw.charging_sessions
WHERE NULLIF(BTRIM(start_date), '') IS NOT NULL
GROUP BY start_date
ORDER BY row_count DESC
LIMIT 20;
-- Check the most common stations.
SELECT
station_name,
    COUNT(*) AS session_rows
    FROM raw.charging_sessions
GROUP BY station_name
ORDER BY session_rows DESC
LIMIT 20;
