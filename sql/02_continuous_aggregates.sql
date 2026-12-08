-- 02_continuous_aggregates.sql
-- Create an hourly Continuous Aggregate materialized view and attach an automatic refresh policy.

CREATE MATERIALIZED VIEW IF NOT EXISTS sensor_hourly_summary
WITH (timescaledb.continuous) AS
SELECT
    time_bucket('1 hour', time) AS bucket,
    device_id,
    location,
    ROUND(AVG(temperature)::numeric, 2) AS avg_temp,
    MIN(temperature) AS min_temp,
    MAX(temperature) AS max_temp,
    ROUND(AVG(humidity)::numeric, 2) AS avg_humidity,
    ROUND(MIN(battery_pct)::numeric, 2) AS min_battery,
    COUNT(*) AS sample_count
FROM sensor_readings
GROUP BY bucket, device_id, location
WITH DATA;

SELECT add_continuous_aggregate_policy(
    'sensor_hourly_summary',
    start_offset => INTERVAL '3 days',
    end_offset => INTERVAL '1 hour',
    schedule_interval => INTERVAL '1 hour',
    if_not_exists => TRUE
);
