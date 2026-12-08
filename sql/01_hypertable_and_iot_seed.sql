-- 01_hypertable_and_iot_seed.sql
-- Create a time-series table, convert it to a TimescaleDB Hypertable (1-day chunks),
-- and simulate 7 days of IoT sensor telemetry (3,365 rows across 5 devices in 3 locations).

CREATE TABLE IF NOT EXISTS sensor_readings (
    time TIMESTAMPTZ NOT NULL,
    device_id TEXT NOT NULL,
    location TEXT NOT NULL,
    temperature DOUBLE PRECISION NOT NULL,
    humidity DOUBLE PRECISION NOT NULL,
    battery_pct DOUBLE PRECISION NOT NULL
);

SELECT create_hypertable(
    'sensor_readings',
    by_range('time', INTERVAL '1 day'),
    if_not_exists => TRUE
);

CREATE INDEX IF NOT EXISTS idx_sensor_device_time
    ON sensor_readings (device_id, time DESC);

INSERT INTO sensor_readings (time, device_id, location, temperature, humidity, battery_pct)
SELECT
    ts AS time,
    d.device_id,
    d.location,
    ROUND((d.base_temp + 4.5 * SIN(EXTRACT(EPOCH FROM ts) / 86400.0 * 2 * PI()) + (RANDOM() - 0.5) * 1.8)::numeric, 2)::double precision AS temperature,
    ROUND((d.base_hum - 6.0 * SIN(EXTRACT(EPOCH FROM ts) / 86400.0 * 2 * PI()) + (RANDOM() - 0.5) * 3.0)::numeric, 2)::double precision AS humidity,
    GREATEST(15.0, ROUND((100.0 - (EXTRACT(EPOCH FROM (NOW() - (NOW() - INTERVAL '7 days')) - (NOW() - ts)) / 86400.0) * d.drain_rate)::numeric, 2)::double precision) AS battery_pct
FROM generate_series(NOW() - INTERVAL '7 days', NOW(), INTERVAL '15 minutes') AS ts
CROSS JOIN (
    VALUES
        ('sensor-bkk-01', 'Bangkok Lab',   28.5, 68.0, 2.1),
        ('sensor-bkk-02', 'Bangkok Lab',   27.8, 65.0, 1.8),
        ('sensor-cnx-01', 'Chiang Mai',    22.4, 58.0, 1.5),
        ('sensor-cnx-02', 'Chiang Mai',    23.1, 60.0, 2.4),
        ('sensor-hkt-01', 'Phuket Marine', 30.2, 76.0, 2.9)
) AS d(device_id, location, base_temp, base_hum, drain_rate);
