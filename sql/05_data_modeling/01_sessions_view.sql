CREATE OR REPLACE VIEW analytics.sessions AS
SELECT *,
       EXTRACT(EPOCH FROM total_duration) / 3600 AS total_hours,
       EXTRACT(EPOCH FROM charging_time) / 3600 AS charging_hours,
       GREATEST(EXTRACT(EPOCH FROM total_duration - charging_time) / 60, 0) AS idle_minutes,
       EXTRACT(HOUR FROM started_at)::int AS start_hour,
       date_trunc('month', started_at)::date AS month,
       energy_kwh = 0 AS is_zero_energy,
       total_duration > INTERVAL '24 hours' AS is_over_24h
FROM staging.charging_sessions;
