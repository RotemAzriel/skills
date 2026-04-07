# Glossary

## Related Context
- Architecture: [architecture.md](./architecture.md)
- Fee Structure: [fee-structure.md](./fee-structure.md)
- Conventions: [conventions.md](./conventions.md)

## Domain Terms

| Term | Definition |
|------|-----------|
| **Pair cost** | Combined cost of YES + NO positions across both platforms. Profit = $1.00 − pair_cost − fees. |
| **Fill buffer** | Extra cents added to limit price to increase fill probability. Tiered by pair cost. |
| **Unwind** | Closing a one-sided position after the other leg fails to fill. Incurs realized loss. |
| **FOK** | Fill-Or-Kill: order type that fills entirely or cancels immediately. Used for Polymarket arb legs. |
| **IOC** | Immediate-Or-Cancel: fills what it can and cancels the rest. Used for Kalshi legs. |
| **GTC** | Good-Til-Cancelled: order persists until filled or manually cancelled. |
| **TTE** | Time To Expiry: minutes remaining until the 15-minute market window settles. |
| **Flat window gate** | Pre-flight check that skips trades when both platform mids are 48–52c (oracle divergence risk). |
| **Settlement window** | The 15-minute interval (e.g., 12:00–12:15 UTC) that defines a single market. |
| **Pre-flight gate** | Series of validation checks in `LiveTrader` before order execution (health, exposure, cooldowns). |
| **Circuit breaker** | Safety mechanism that halts all trading when cumulative losses exceed a threshold ($5 in PHASE_1). |
| **Halt state** | Persisted flag in `data/halt_state.json` that blocks trading across restarts until operator clears it. |
| **Repricing** | Walking the fresh REST orderbook to find executable price before submitting limit order. |
| **Window key** | Unique identifier for a market: `(asset, settlement_time)`. Used for per-window cooldowns and position tracking. |
| **Staleness decay** | `max_price_age_seconds` gate that rejects prices older than threshold to prevent stale execution. |
| **Depth ratio** | Ratio of available orderbook depth to desired trade quantity. Below 1.0 triggers thin-book rejection. |
| **Kelly criterion** | Position sizing formula based on edge and win probability. Currently in shadow mode (logs only). |
