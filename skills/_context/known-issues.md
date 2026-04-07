# Known Issues

## Related Context
- Architecture: [architecture.md](./architecture.md)
- Conventions: [conventions.md](./conventions.md)
- Data Paths: [data-paths.md](./data-paths.md)
- Glossary: [glossary.md](./glossary.md)

## Active Issues and Watch Items
| Issue | Current State | Workaround / Operator Action |
|---|---|---|
| WS-first execution path not always enabled in conservative phases | Feature is present but phase-dependent | Keep system in configured preset unless explicitly advancing phase |
| Circuit breaker/halt states persist across restarts via `data/halt_state.json` | Trading may remain blocked after restart | Inspect halt state before restart; clear only with explicit operator approval code |
| One-sided fills can produce unhedged exposure | Retry-before-unwind mitigates but doesn't eliminate | Monitor unwind frequency; tune fill buffers per platform |
| Kalshi orderbook depth can be thin on some contracts | Low liquidity causes rejections or partial fills | Use `debug-liquidity` skill; consider wider fill buffers for Kalshi leg |
| `max_price_age_seconds` rejections during low-activity periods | Stale price safety gate fires during quiet markets | Tune threshold per market activity level; check scanner skip stats |
| Orderbook repricing may lag fast-moving markets | Detected price may differ from execution price | Monitor slippage metrics; reduce `scan_interval_seconds` if needed |

## Validation Focus Areas
1. Service health and reconnect behavior after deploy.
2. One-sided fill and unwind frequency trends.
3. Pair-cost drift between detection and execution.
4. Dashboard heartbeat and position visibility consistency.
5. Rejection rate trends — target <30% scanner-to-execution rejection rate.
6. Fill buffer tier effectiveness across market conditions.
