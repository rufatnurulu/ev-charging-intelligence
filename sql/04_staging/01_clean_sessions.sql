-- Remove exact duplicates, fix mixed date formats, apply data types.
-- Some values are stored as Excel serial numbers (e.g. 42845.7383).
DROP TABLE IF EXISTS staging.charging_sessions CASCADE;
CREATE TABLE staging.charging_sessions AS
WITH deduplicated AS (SELECT DISTINCT * FROM raw.charging_sessions)
SELECT TRIM(station_name) AS station_name, port_number, port_type, plug_type, mac_address,
       CASE WHEN start_date ~ '^\d+(\.\d+)?$'
            THEN date_trunc('minute', TIMESTAMP '1899-12-30' + start_date::double precision * INTERVAL '1 day' + INTERVAL '30 seconds')
            ELSE to_timestamp(start_date, 'MM/DD/YYYY HH24:MI')::timestamp END AS started_at,
       CASE WHEN end_date ~ '^\d+(\.\d+)?$'
            THEN date_trunc('minute', TIMESTAMP '1899-12-30' + end_date::double precision * INTERVAL '1 day' + INTERVAL '30 seconds')
            ELSE to_timestamp(end_date, 'MM/DD/YYYY HH24:MI')::timestamp END AS ended_at,
       CASE WHEN total_duration ~ '^\d+(\.\d+)?$'
            THEN total_duration::double precision * INTERVAL '1 day'
            ELSE total_duration::interval END AS total_duration,
       CASE WHEN charging_time ~ '^\d+(\.\d+)?$'
            THEN charging_time::double precision * INTERVAL '1 day'
            ELSE charging_time::interval END AS charging_time,
       energy_kwh::numeric AS energy_kwh,
       fee::numeric AS fee,
       user_id, ended_by
FROM deduplicated;

-- Fix inconsistent station names (e.g. "BRYANT # 1" vs "BRYANT #1")
UPDATE staging.charging_sessions SET station_name = REPLACE(station_name, '# ', '#');
