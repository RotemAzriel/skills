# Config Presets

## Related Context
- Architecture: [architecture.md](./architecture.md)
- Conventions: [conventions.md](./conventions.md)
- Fee Structure: [fee-structure.md](./fee-structure.md)

## Preset Comparison

All presets are defined in `config/live_test_config.py` as instances of `LiveTestConfig`.

| Parameter | PHASE_1 | PHASE_2 | PHASE_3 | PHASE_4 | PRODUCTION | SCALED_1 | SCALED_2 |
|-----------|---------|---------|---------|---------|------------|----------|----------|
| `trade_quantity` | 5 | 5 | 5 | 5 | 5 | 5 | 10 |
| `max_open_positions` | 1 | 1 | 6 | 9 | 1 | 6 | 9 |
| `max_pair_cost` | 0.94 | 0.92 | 0.90 | 0.92 | 0.92 | 0.92 | 0.92 |
| `trade_cooldown_seconds` | 15 | 30 | 30 | 30 | 30 | 15 | 10 |
| `circuit_breaker_loss_limit` | $5 | $5 | $8 | $10 | $5 | $10 | $20 |
| `use_ws_execution` | false | true | true | true | true | true | true |
| `use_parallel_execution` | true | — | — | — | — | — | — |
| `balance_per_platform` | $50 | $50 | $50 | $50 | $50 | $100 | $200 |
| `max_trades_per_hour` | 10 | 10 | 15 | 20 | 10 | 30 | 60 |
| `kelly_enabled` | true (shadow) | — | — | — | — | — | — |

## Phase Transition Prerequisites

| Transition | Prerequisites |
|-----------|--------------|
| PHASE_1 → PHASE_2 | 48h soak with <25% unwind rate, 0 circuit breaker trips |
| PHASE_2 → PHASE_3 | Stable single-asset profits, WS execution validated |
| PHASE_3 → PHASE_4 | Multi-coin running 24h+ without incident |
| PHASE_4 → PRODUCTION | Sustained positive P&L across 3+ days |
| PRODUCTION → SCALED_1 | Account top-up to $100/platform, proven track record |
| SCALED_1 → SCALED_2 | Account top-up to $200/platform, volume discount eligibility |

## Current Active Preset
**PHASE_1** — single position, BTC active, parallel execution, Kelly in shadow mode.

See `config/live_test_config.py` for complete parameter definitions.
