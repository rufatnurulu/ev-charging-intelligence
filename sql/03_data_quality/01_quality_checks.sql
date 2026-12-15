
-- Project: EV Charging Intelligence
-- Purpose: Check missing values and exact duplicate rows in raw data.

-- 1. Total number of raw records.
SELECT
    COUNT(*) AS total_rows
FROM raw.charging_sessions;


-- 2. Detect NULL, empty and whitespace-only values
-- across all 33 columns.

SELECT
    fields.column_name,
    COUNT(*) FILTER (
        WHERE NULLIF(BTRIM(fields.value), '') IS NULL
    ) AS missing_rows
FROM raw.charging_sessions AS t
CROSS JOIN LATERAL (
    VALUES
        ('station_name', t.station_name),
        ('mac_address', t.mac_address),
        ('org_name', t.org_name),
        ('start_date', t.start_date),
        ('start_time_zone', t.start_time_zone),
        ('end_date', t.end_date),
        ('end_time_zone', t.end_time_zone),
        ('transaction_date', t.transaction_date),
        ('total_duration', t.total_duration),
        ('charging_time', t.charging_time),
        ('energy_kwh', t.energy_kwh),
        ('ghg_savings_kg', t.ghg_savings_kg),
        ('gasoline_savings_gallons', t.gasoline_savings_gallons),
        ('port_type', t.port_type),
        ('port_number', t.port_number),
        ('plug_type', t.plug_type),
        ('evse_id', t.evse_id),
        ('address_1', t.address_1),
        ('city', t.city),
        ('state_province', t.state_province),
        ('postal_code', t.postal_code),
        ('country', t.country),
        ('latitude', t.latitude),
        ('longitude', t.longitude),
        ('currency', t.currency),
        ('fee', t.fee),
        ('ended_by', t.ended_by),
        ('plug_in_event_id', t.plug_in_event_id),
        ('driver_postal_code', t.driver_postal_code),
        ('user_id', t.user_id),
        ('county', t.county),
        ('system_sn', t.system_sn),
        ('model_number', t.model_number)
) AS fields(column_name, value)
GROUP BY fields.column_name
HAVING COUNT(*) FILTER (
    WHERE NULLIF(BTRIM(fields.value), '') IS NULL
) > 0
ORDER BY missing_rows DESC, fields.column_name;


-- 3. Count exact duplicate rows.
SELECT
    COUNT(*) - COUNT(DISTINCT t) AS exact_duplicate_rows
FROM raw.charging_sessions AS t;


-- 4. Check repeated event IDs.
-- Repeated IDs are not automatically exact duplicates.

SELECT
    COUNT(*) AS repeated_event_id_groups
FROM (
    SELECT BTRIM(plug_in_event_id)
    FROM raw.charging_sessions
    WHERE NULLIF(BTRIM(plug_in_event_id), '') IS NOT NULL
    GROUP BY BTRIM(plug_in_event_id)
    HAVING COUNT(*) > 1
) AS repeated_ids;
