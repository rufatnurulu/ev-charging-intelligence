-- Query Optimization: Indexes
-- Create indexes on frequently filtered columns.

CREATE INDEX IF NOT EXISTS idx_staging_sessions_started_at
    ON staging.charging_sessions (started_at);

CREATE INDEX IF NOT EXISTS idx_staging_sessions_station_name
    ON staging.charging_sessions (station_name);

CREATE INDEX IF NOT EXISTS idx_staging_sessions_user_id
    ON staging.charging_sessions (user_id);

-- Update planner statistics after index creation.
ANALYZE staging.charging_sessions;

-- Inspect available indexes.
SELECT
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'staging'
ORDER BY tablename, indexname;
