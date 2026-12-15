-- Idle Fee Scenarios for Power BI
CREATE OR REPLACE VIEW analytics.idle_fee_scenarios AS
WITH thresholds AS (
    SELECT unnest(ARRAY[15, 30, 60, 120]) AS free_minutes
),
eligible_sessions AS (
    SELECT idle_minutes
    FROM analytics.sessions
    WHERE NOT is_over_24h
)
SELECT
    t.free_minutes,
    COUNT(*) FILTER (
        WHERE s.idle_minutes > t.free_minutes
    ) AS affected_sessions,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE s.idle_minutes > t.free_minutes
        ) / COUNT(*),
        2
    ) AS affected_pct,
    ROUND(
        SUM(GREATEST(s.idle_minutes - t.free_minutes, 0)) / 60.0,
        2
    ) AS excess_idle_hours
FROM thresholds t
CROSS JOIN eligible_sessions s
GROUP BY t.free_minutes
ORDER BY t.free_minutes;
