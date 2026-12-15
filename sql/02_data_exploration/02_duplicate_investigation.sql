-- Project: EV Charging Intelligence
-- Purpose: Investigate repeated event IDs and exact duplicate rows.
-- These checks are exploratory; repeated event IDs are not automatically duplicates.

-- 1. Investigate repeated plug_in_event_id values.
-- Compare whether repeated IDs have different session attributes.

SELECT
    BTRIM(plug_in_event_id) AS event_id,
    COUNT(*) AS row_count,
    COUNT(DISTINCT station_name) AS station_variants,
    COUNT(DISTINCT start_date) AS start_date_variants,
    COUNT(DISTINCT start_time_zone) AS start_timezone_variants,
    COUNT(DISTINCT end_date) AS end_date_variants,
    COUNT(DISTINCT end_time_zone) AS end_timezone_variants,
    COUNT(DISTINCT energy_kwh) AS energy_variants,
    COUNT(DISTINCT fee) AS fee_variants
FROM raw.charging_sessions
WHERE NULLIF(BTRIM(plug_in_event_id), '') IS NOT NULL
GROUP BY BTRIM(plug_in_event_id)
HAVING COUNT(*) > 1
ORDER BY row_count DESC, event_id;

-- 2. Identify exact duplicate groups across all 33 raw columns.
-- extra_duplicate_rows counts copies beyond the first row in each group.

SELECT
    COUNT(*) AS duplicate_groups,
    COALESCE(SUM(group_rows - 1), 0) AS extra_duplicate_rows
FROM (
    SELECT COUNT(*) AS group_rows
    FROM raw.charging_sessions
    GROUP BY
        station_name,
        mac_address,
        org_name,
        start_date,
        start_time_zone,
        end_date,
        end_time_zone,
        transaction_date,
        total_duration,
        charging_time,
        energy_kwh,
        ghg_savings_kg,
        gasoline_savings_gallons,
        port_type,
        port_number,
        plug_type,
        evse_id,
        address_1,
        city,
        state_province,
        postal_code,
        country,
        latitude,
        longitude,
        currency,
        fee,
        ended_by,
        plug_in_event_id,
        driver_postal_code,
        user_id,
        county,
        system_sn,
        model_number
    HAVING COUNT(*) > 1
) AS duplicate_rows;
