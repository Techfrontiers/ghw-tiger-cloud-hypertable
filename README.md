# Tiger Cloud Hypertable, IoT Simulation & Continuous Aggregates

Built on **Tiger Cloud (TimescaleDB)** via **Tiger CLI v0.30.0** and **Tiger MCP** for **MLH Global Hack Week: Open Source Week (December 2026)**.

## Live Tiger Cloud Service
- **Project ID:** `dcsg92fr5x`
- **Service Name / ID:** `ghw-hypertable-db` (`eo6e7zleqj`)
- **Engine:** TimescaleDB (PostgreSQL + `time-series` add-on, `us-east-1`)
- **Console Overview:** `https://console.cloud.tigerdata.com/projects/dcsg92fr5x/services/eo6e7zleqj/overview`

## What's Included
1. **[sql/01_hypertable_and_iot_seed.sql](sql/01_hypertable_and_iot_seed.sql)** — Creates `sensor_readings`, converts it into a **Hypertable** partitioned into 1-day chunks, adds a composite `(device_id, time DESC)` index, and simulates **3,365 realistic IoT readings** (5 sensors across Bangkok Lab, Chiang Mai, and Phuket Marine over 7 days at 15-minute intervals with diurnal temperature/humidity curves and battery drain).
2. **[sql/02_continuous_aggregates.sql](sql/02_continuous_aggregates.sql)** — Creates the `sensor_hourly_summary` **Continuous Aggregate** using `time_bucket('1 hour', time)` and registers an automated hourly refresh policy (Job ID `1001`).
3. **[sql/03_reusable_queries.sql](sql/03_reusable_queries.sql)** — Reusable metadata inspection and dashboard queries.
4. **[sql/04_realtime_financial_data.sql](sql/04_realtime_financial_data.sql)** & **[scripts/ingest_coinbase.py](scripts/ingest_coinbase.py)** — Real-time financial market tick ingestion pipeline (`crypto_ticks` Hypertable + `crypto_ohlcv_1m` 1-minute OHLCV candlestick Continuous Aggregate) fed from live Coinbase spot prices (`BTC-USD`, `ETH-USD`, `SOL-USD`).

## Verified Live Results from Tiger Cloud (`eo6e7zleqj`)

### 1. Time-Based Partitioning (`timescaledb_information.chunks`)
The Hypertable automatically partitioned 7 days of telemetry into **8 daily chunks**:

| Chunk Name | Range Start (UTC) | Range End (UTC) |
|---|---|---|
| `_hyper_1_1_chunk` | `2026-12-01 00:00:00+00` | `2026-12-02 00:00:00+00` |
| `_hyper_1_2_chunk` | `2026-12-02 00:00:00+00` | `2026-12-03 00:00:00+00` |
| `_hyper_1_3_chunk` | `2026-12-03 00:00:00+00` | `2026-12-04 00:00:00+00` |
| `_hyper_1_4_chunk` | `2026-12-04 00:00:00+00` | `2026-12-05 00:00:00+00` |
| `_hyper_1_5_chunk` | `2026-12-05 00:00:00+00` | `2026-12-06 00:00:00+00` |
| `_hyper_1_6_chunk` | `2026-12-06 00:00:00+00` | `2026-12-07 00:00:00+00` |
| `_hyper_1_7_chunk` | `2026-12-07 00:00:00+00` | `2026-12-08 00:00:00+00` |
| `_hyper_1_8_chunk` | `2026-12-08 00:00:00+00` | `2026-12-09 00:00:00+00` |

### 2. Location Dashboard Summary (`sensor_hourly_summary`)

| Location | Devices | Total Samples | Avg Temp (°C) | Min Temp (°C) | Max Temp (°C) | Avg Humidity (%) |
|---|---:|---:|---:|---:|---:|---:|
| Bangkok Lab | 2 | 1,346 | 28.17 | 22.57 | 33.66 | 66.48 |
| Chiang Mai | 2 | 1,346 | 22.78 | 17.06 | 28.44 | 59.00 |
| Phuket Marine | 1 | 673 | 30.27 | 24.92 | 35.54 | 75.93 |

### 3. Real-Time Financial Data OHLCV Candlesticks (`crypto_ohlcv_1m`)
Ingested **1,083 market ticks** (`BTC-USD`, `ETH-USD`, `SOL-USD`) anchored to live Coinbase spot prices into the `crypto_ticks` Hypertable and aggregated into 1-minute candlesticks:

| Minute Bucket (UTC) | Symbol | Open | High | Low | Close | Volume | Trades |
|---|---|---:|---:|---:|---:|---:|---:|
| `2026-12-08 03:01:00+00` | BTC-USD | 46,925.101 | 46,949.744 | 46,839.155 | 46,839.155 | 5.175 | 5 |
| `2026-12-08 03:01:00+00` | ETH-USD | 1,432.454 | 1,433.938 | 1,430.540 | 1,430.540 | 65.069 | 5 |
| `2026-12-08 03:01:00+00` | SOL-USD | 59.398 | 59.429 | 59.280 | 59.280 | 1,167.471 | 5 |

## Author
- **Phitthaya Boonmee** ([@Techfrontiers](https://github.com/Techfrontiers))
- Built during MLH Global Hack Week: Open Source Week 2026
