-- Result: 259,415 rows; user_id is missing in 7,677 (~3%).
-- No missing values in energy_kwh, fee, total_duration, charging_time.
-- Decision: keep all rows; exclude missing user_id only from user-level analysis.
SELECT
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE energy_kwh IS NULL) AS missing_energy,
    COUNT(*) FILTER (WHERE fee IS NULL) AS missing_fee,
    COUNT(*) FILTER (WHERE total_duration IS NULL) AS missing_total_duration,
    COUNT(*) FILTER (WHERE charging_time IS NULL) AS missing_charging_time,
    COUNT(*) FILTER (WHERE user_id IS NULL) AS missing_user_id
FROM raw.charging_sessions;
