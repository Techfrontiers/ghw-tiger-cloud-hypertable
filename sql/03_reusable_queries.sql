-- 03_reusable_queries.sql
-- Reusable analytical queries for Hypertable inspection and dashboard acceleration.

-- 1. Verify Hypertable metadata
SELECT hypertable_name, num_dimensions, num_chunks, compression_enabled
FROM timescaledb_information.hypertables
WHERE hypertable_name = 'sensor_readings';

-- 2. Inspect daily time-based chunks
SELECT chunk_name, range_start, range_end
FROM timescaledb_information.chunks
WHERE hypertable_name = 'sensor_readings'
ORDER BY range_start;

-- 3. Fast location-level dashboard summary powered by Continuous Aggregate
SELECT location,
       COUNT(DISTINCT device_id) AS devices,
       SUM(sample_count) AS total_samples,
       ROUND(AVG(avg_temp)::numeric, 2) AS avg_temp_c,
       MIN(min_temp) AS min_temp_c,
       MAX(max_temp) AS max_temp_c,
       ROUND(AVG(avg_humidity)::numeric, 2) AS avg_humidity_pct
FROM sensor_hourly_summary
GROUP BY location
ORDER BY location;

-- 4. Latest hourly buckets per device
SELECT bucket, device_id, location, avg_temp, min_temp, max_temp, avg_humidity, sample_count
FROM sensor_hourly_summary
ORDER BY bucket DESC, device_id
LIMIT 10;
