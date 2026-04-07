# Architecture

## Related Context
- Conventions: [conventions.md](./conventions.md)
- API Reference: [api-reference.md](./api-reference.md)
- Fee Structure: [fee-structure.md](./fee-structure.md)
- Known Issues: [known-issues.md](./known-issues.md)
- Data Paths: [data-paths.md](./data-paths.md)
- Glossary: [glossary.md](./glossary.md)
- Config Presets: [config-presets.md](./config-presets.md)

## Runtime Topology
- Scanner entrypoint: `/Users/rotemazriel/Trading/prediction-market-arbitrage-main/scripts/deploy/run_cross_platform.py`
- Core scanner: `/Users/rotemazriel/Trading/prediction-market-arbitrage-main/agents/market_maker/cross_platform_scanner.py`
- Execution engine: `/Users/rotemazriel/Trading/prediction-market-arbitrage-main/agents/services/live_trader.py`
- Dashboard backend: `/Users/rotemazriel/Trading/prediction-market-arbitrage-main/dashboard/backend`
- Dashboard frontend: `/Users/rotemazriel/Trading/prediction-market-arbitrage-main/dashboard/frontend`

## Service Management (Systemd-First)
- Bot service: `sigma-bot`
- Dashboard service: `sigma-dashboard`
- Primary logs: `journalctl -u sigma-bot`, `journalctl -u sigma-dashboard`
- Legacy fallback: screen sessions (`bot`, `dashboard`) only when systemd path is unavailable.

## External Integrations
- Polymarket CLOB REST and WebSocket for market data and order execution.
- Kalshi REST and WebSocket for market data and order execution.
- AWS EC2: `i-084c323371e9923e4` in `eu-west-1` (Dublin), IP `52.48.230.234`.

## Execution Flow (Live Trading)
1. Scanner discovers synchronized market pairs.
2. Pre-flight gates run in `LiveTrader` (health, exposure, cooldowns, limits).
3. Parallel checks validate API health and orderbook depth.
4. `max_price_age_seconds` gate rejects stale prices (configurable per preset).
5. Leg execution path is chosen by configuration (parallel/REST/WS modes).
6. Orderbook repricing adjusts limit prices based on live depth snapshots.
7. Success path persists position state to `data/positions`.
8. Failure path triggers retry-before-unwind, then unwinds and state updates.

## Rejection Logger
- Located in execution pipeline; logs every rejected opportunity with cause.
- Rejection categories: stale_price, low_liquidity, insufficient_edge, execution_error, rate_limit.
- Data written to `data/logs/` for post-hoc analysis via `analyze-performance` skill.

## Orderbook Recorder
- Captures depth snapshots at scan time for offline analysis.
- Data written to `data/orderbook_recordings/` as JSON.
- Used by `debug-liquidity` skill to assess market depth patterns.

## State and Data Paths
- Position tracker: `/Users/rotemazriel/Trading/prediction-market-arbitrage-main/data/positions`
- Runtime logs on VM: `/opt/polymarket-bot/cross_platform.log` and journalctl service logs
- Tests: `/Users/rotemazriel/Trading/prediction-market-arbitrage-main/tests`
- Operational scripts: `/Users/rotemazriel/Trading/prediction-market-arbitrage-main/scripts`

## Operational Layers
- Monitoring: health checks, service status, logs, dashboard API.
- Trading safety: circuit breaker, exposure limits, cooldowns, stop-loss thresholds.
- Deployment: script-driven packaging and service restart flow.
