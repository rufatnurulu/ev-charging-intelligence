-- Missing values
SELECT COUNT(*) AS total_rows,
       COUNT(*) FILTER (WHERE energy_kwh IS NULL) AS missing_energy,
       COUNT(*) FILTER (WHERE fee IS NULL) AS missing_fee,
       COUNT(*) FILTER (WHERE user_id IS NULL) AS missing_user_id
FROM raw.charging_sessions;

-- Exact duplicate rows
SELECT COUNT(*) - COUNT(DISTINCT t) AS exact_duplicates
FROM raw.charging_sessions AS t;
