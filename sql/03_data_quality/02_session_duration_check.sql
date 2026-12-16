-- Project: EV Charging Intelligence
-- Purpose: Identify unusually long charging sessions.
--
-- Sessions longer than 24 hours are flagged for review.
-- They are retained in staging and are not deleted.

-- 1. Summary of session duration quality.

SELECT
    COUNT(*) AS cleaned_sessions,

    COUNT(*) FILTER (
        WHERE total_duration IS NULL
    ) AS missing_duration_rows,

    COUNT(*) FILTER (
        WHERE total_duration > make_interval(hours => 24)
    ) AS sessions_over_24h,

    COUNT(*) FILTER (
        WHERE total_duration > make_interval(hours => 100)
    ) AS sessions_over_100h,

    COUNT(*) FILTER (
        WHERE total_duration IS NOT NULL
          AND total_duration <= make_interval(hours => 24)
    ) AS eligible_sessions

FROM staging.charging_sessions;


-- 2. Inspect individual sessions exceeding 24 hours.
-- These records remain in the cleaned staging table.

SELECT
    station_name,
    plug_in_event_id,
    total_duration

FROM staging.charging_sessions

WHERE total_duration > make_interval(hours => 24)

ORDER BY
    total_duration DESC,
    station_name,
    plug_in_event_id;
