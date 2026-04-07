---
name: enable-phase
description: Transition runtime from one phase preset to another with explicit safety checks. Use when promoting trading behavior between PHASE_1/2/3/4/PRODUCTION.
disable-model-invocation: true
allowed-tools: Read, Grep, Bash(ssh *), Bash(.venv/bin/python *)
---

# Enable Phase

## Purpose
Advance or roll back runtime phase presets under controlled operational checks. Phase transitions change position limits, execution modes, and risk thresholds.

## Context
- References: [conventions](../_context/conventions.md), [known-issues](../_context/known-issues.md)
- Security: credentials remain human-managed only.
- Phase progression: `PHASE_1` → `PHASE_2` → `PHASE_3` → `PHASE_4` → `PRODUCTION` → `SCALED_1` → `SCALED_2`.
- Config file: `config/live_test_config.py` — all presets defined there.
- Runtime flag: `--config-preset PHASE_1` in `scripts/deploy/run_cross_platform.py`.

## Phase Differences (Key)

| Param | PHASE_1 | PHASE_2 | PHASE_3 | PRODUCTION |
|---|---|---|---|---|
| max_open_positions | 1 | 1 | 6 | 1 |
| use_ws_execution | False | True | True | True |
| use_parallel_execution | True | — | — | — |
| max_pair_cost | 0.94 | 0.92 | 0.90 | 0.92 |
| trade_cooldown_seconds | 15 | 30 | 30 | 30 |
| circuit_breaker_loss_limit | 5.00 | 5.00 | 8.00 | 5.00 |

## Steps

1. **Confirm source and target phases** from `$ARGUMENTS`:
   ```bash
   cd /Users/rotemazriel/Trading/prediction-market-arbitrage-main
   .venv/bin/python -c "
   from config.live_test_config import PHASE_1, PHASE_2
   print('=== CURRENT (PHASE_1) ===')
   PHASE_1.log_active_config()
   print('=== TARGET (PHASE_2) ===')
   PHASE_2.log_active_config()
   "
   ```

2. **Review prerequisites** — each phase has entry criteria:
   - PHASE_1 → PHASE_2: WS USER channel latency confirmed < 1s (needs data collection)
   - PHASE_2 → PHASE_3: 20+ successful trades, stable fill rate
   - PHASE_3 → PRODUCTION: Multi-asset soak test passed, circuit breaker not tripped
   - Ask operator to confirm prerequisites are met.

3. **Audit open positions** — ensure no blocking positions before phase change:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'curl -sS http://localhost:8080/api/v1/positions/authoritative'
   ```

4. **Stop current bot** on AWS:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo systemctl stop sigma-bot'
   ```

5. **Update deploy script** to use new preset — edit `scripts/deploy/run_cross_platform.py` or the systemd service `ExecStart` line to reference the target preset name.

6. **Deploy updated files to AWS** via SCP then restart:
   ```bash
   scp -i ~/.ssh/sigma-soak-dublin-key.pem scripts/run_live_test.py ubuntu@52.48.230.234:/opt/polymarket-bot/scripts/
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 'sudo systemctl start sigma-bot'
   ```

7. **Verify startup logs** show correct preset:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo journalctl -u sigma-bot -n 80 --no-pager | grep -i "ACTIVE TRADING CONFIGURATION" -A 30'
   ```

8. **Monitor for 30 minutes** — watch for execution errors, unexpected gate rejections:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo journalctl -u sigma-bot -f --no-pager'
   ```

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | yes | - | Source and target phase preset names (e.g., `PHASE_1 PHASE_2`). |

## Expected Output
- Bot running with new phase preset.
- Startup logs confirm correct parameters.
- No immediate errors or circuit breaker trips.

## Verification
1. `systemctl status sigma-bot` → active.
2. Startup logs show target preset values.
3. Dashboard health endpoint responds.
4. No error/warning patterns in first 30 minutes of logs.

## Rollback
1. Edit back to previous preset name.
2. Redeploy to AWS: `scp` the updated file then `sudo systemctl restart sigma-bot`.
3. Verify rollback in startup logs.

## Related Skills
- [tune-parameters](../tune-parameters/SKILL.md)
- [deploy-gcp](../deploy-gcp/SKILL.md)
- [check-bot-health](../check-bot-health/SKILL.md)
