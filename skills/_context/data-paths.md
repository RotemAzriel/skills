# Data Paths

## Related Context
- Architecture: [architecture.md](./architecture.md)
- Conventions: [conventions.md](./conventions.md)
- Known Issues: [known-issues.md](./known-issues.md)

## Data Directory Structure

| Directory | Purpose | Format |
|-----------|---------|--------|
| `data/positions/` | Active and settled arb position records | JSON |
| `data/live_trades/` | Executed live trade logs | JSON |
| `data/paper_trades/` | Simulated paper trading results | JSON |
| `data/logs/` | Application logs with rejection data | Text/JSON |
| `data/orderbook_recordings/` | Depth snapshots at scan time | JSON |
| `data/monitoring/` | Health check and metric data | JSON |

## Critical State Files

| File | Purpose | Safety |
|------|---------|--------|
| `data/positions/arb_positions.json` | Authoritative position tracker | Never delete without backup; atomic writes only |
| `data/halt_state.json` | Circuit breaker / trading halt persistence | Inspect before clearing; requires operator approval |

## Local vs GCP Paths

| Context | Base Path |
|---------|-----------|
| Local development | `/Users/rotemazriel/Trading/prediction-market-arbitrage-main/data/` |
| GCP production | `/opt/polymarket-bot/data/` |
| GCP logs (systemd) | `journalctl -u sigma-bot` |
| GCP log file | `/opt/polymarket-bot/cross_platform.log` |

## Safety Rules
- Position data files: never delete without creating a backup first.
- All writes to position tracker must be atomic (write-to-temp then rename).
- Log and recording files are append-only during runtime.
- Always inspect `halt_state.json` before clearing — it may indicate an active safety condition.
- GCP paths differ from local paths — always use config-driven path resolution.
