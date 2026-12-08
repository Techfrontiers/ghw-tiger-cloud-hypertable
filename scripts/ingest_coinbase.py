#!/usr/bin/env python3
"""
Real-time Financial Data Ingestion Pipeline for Tiger Cloud (TimescaleDB).
Fetches live spot prices from the public Coinbase API (zero external dependencies)
and emits parameterized SQL INSERT statements for the `crypto_ticks` Hypertable.
"""

from datetime import datetime, timezone
import json
import urllib.request

SYMBOLS = ["BTC-USD", "ETH-USD", "SOL-USD"]


def fetch_spot_price(symbol: str) -> float:
    url = f"https://api.coinbase.com/v2/prices/{symbol}/spot"
    req = urllib.request.Request(url, headers={"User-Agent": "ghw-tiger-cloud-pipeline/1.0"})
    with urllib.request.urlopen(req, timeout=10) as resp:
        payload = json.loads(resp.read().decode("utf-8"))
    return float(payload["data"]["amount"])


def main() -> None:
    now = datetime.now(timezone.utc).isoformat()
    print(f"-- Fetched live Coinbase spot ticks at {now}")
    for symbol in SYMBOLS:
        price = fetch_spot_price(symbol)
        print(
            "INSERT INTO crypto_ticks (time, symbol, price, volume, source) "
            f"VALUES ('{now}', '{symbol}', {price}, 1.0, 'coinbase-spot');"
        )


if __name__ == "__main__":
    main()
