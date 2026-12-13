SELECT 'station_name' AS column_name,
     COUNT(*) FILTER (WHERE NULLIF(BTRIM(station_name), '') IS NULL) AS missing_rows
FROM raw.charging_sessions
UNION ALL
SELECT 'start_date',
     COUNT(*) FILTER (WHERE NULLIF(BTRIM(start_date), '') IS NULL)
FROM raw.charging_sessions
UNION ALL
SELECT 'end_date',
     COUNT(*) FILTER (WHERE NULLIF(BTRIM(end_date), '') IS NULL)
FROM raw.charging_sessions
UNION ALL
SELECT 'total_duration',
     COUNT(*) FILTER (WHERE NULLIF(BTRIM(total_duration), '') IS NULL)
FROM raw.charging_sessions
UNION ALL
SELECT 'charging_time',
     COUNT(*) FILTER (WHERE NULLIF(BTRIM(charging_time), '') IS NULL)
FROM raw.charging_sessions
UNION ALL
SELECT 'energy_kwh',
     COUNT(*) FILTER (WHERE NULLIF(BTRIM(energy_kwh), '') IS NULL)
FROM raw.charging_sessions
UNION ALL
SELECT 'fee',
     COUNT(*) FILTER (WHERE NULLIF(BTRIM(fee), '') IS NULL)
FROM raw.charging_sessions
UNION ALL
SELECT 'user_id',
     COUNT(*) FILTER (WHERE NULLIF(BTRIM(user_id), '') IS NULL)
FROM raw.charging_sessions
ORDER BY missing_rows DESC;