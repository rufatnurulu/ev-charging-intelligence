-- A. Is the event identifier populated and unique?
SELECT
     COUNT(*) AS total_rows,
     COUNT(*) FILTER (
         WHERE NULLIF(BTRIM(plug_in_event_id), '') IS NULL
     ) AS missing_event_id_rows,
     COUNT(DISTINCT NULLIF(BTRIM(plug_in_event_id), '')) AS distinct_event_ids
FROM raw.charging_sessions;
-- B. List event IDs that occur more than once.
SELECT
     BTRIM(plug_in_event_id) AS plug_in_event_id,
     COUNT(*) AS occurrences
FROM raw.charging_sessions
WHERE NULLIF(BTRIM(plug_in_event_id), '') IS NOT NULL
GROUP BY BTRIM(plug_in_event_id)
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 100;
-- Identify duplicate charging events and check whether
-- duplicate records contain conflicting values.

SELECT
    BTRIM(plug_in_event_id) AS plug_in_event_id,
    COUNT(*) AS rows_per_event,
    COUNT(DISTINCT station_name) AS station_variants,
    COUNT(DISTINCT start_date) AS start_date_variants,
    COUNT(DISTINCT start_time_zone) AS timezone_variants,
    COUNT(DISTINCT energy_kwh) AS energy_variants,
    COUNT(DISTINCT fee) AS fee_variants
FROM raw.charging_sessions
WHERE NULLIF(BTRIM(plug_in_event_id), '') IS NOT NULL
GROUP BY BTRIM(plug_in_event_id)
HAVING COUNT(*) > 1
ORDER BY rows_per_event DESC
LIMIT 100;