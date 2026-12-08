-- 04_realtime_financial_data.sql
-- Real-time financial tick Hypertable & 1-minute OHLCV candlestick Continuous Aggregate.

CREATE TABLE IF NOT EXISTS crypto_ticks (
    time TIMESTAMPTZ NOT NULL,
    symbol TEXT NOT NULL,
    price DOUBLE PRECISION NOT NULL,
    volume DOUBLE PRECISION NOT NULL,
    source TEXT NOT NULL DEFAULT 'coinbase-spot'
);

SELECT create_hypertable(
    'crypto_ticks',
    by_range('time', INTERVAL '1 day'),
    if_not_exists => TRUE
);

CREATE INDEX IF NOT EXISTS idx_crypto_symbol_time
    ON crypto_ticks (symbol, time DESC);

CREATE MATERIALIZED VIEW IF NOT EXISTS crypto_ohlcv_1m
WITH (timescaledb.continuous) AS
SELECT
    time_bucket('1 minute', time) AS bucket,
    symbol,
    FIRST(price, time) AS open,
    MAX(price) AS high,
    MIN(price) AS low,
    LAST(price, time) AS close,
    ROUND(SUM(volume)::numeric, 3) AS total_volume,
    COUNT(*) AS trades
FROM crypto_ticks
GROUP BY bucket, symbol
WITH DATA;

-- Query latest 1-minute OHLCV candlesticks
SELECT bucket, symbol, open, high, low, close, total_volume, trades
FROM crypto_ohlcv_1m
ORDER BY bucket DESC, symbol
LIMIT 9;
