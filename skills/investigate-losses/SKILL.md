---
name: investigate-losses
description: Analyze losing trades, unwind outcomes, and fee-adjusted PnL drivers across logs and position records. Use after negative cycles or circuit breaker trips.
context: fork
allowed-tools: Read, Grep, Bash(.venv/bin/python *), Bash(ssh *)
---

# Investigate Losses

## Purpose
Identify concrete root causes for realized losses, separate expected costs from regressions, and provide actionable findings.

## Context
- References: [fee-structure](../_context/fee-structure.md), [known-issues](../_context/known-issues.md)
- Security: never expose secrets.
- Key files: `agents/services/live_trader.py` (execution + unwind), `agents/services/rejection_logger.py` (gate data), `data/positions/arb_positions.json` (position records).
- Loss categories: unwind cost (one-sided fill), retry overpay, fee slippage, stale price execution.

## Steps

1. **Load position records** and filter to loss-bearing trades:
   ```bash
   cd /Users/rotemazriel/Trading/prediction-market-arbitrage-main
   .venv/bin/python -c "
   import json
   from pathlib import Path
   p = Path('data/positions/arb_positions.json')
   if not p.exists():
       print('No local positions file')
   else:
       positions = json.loads(p.read_text())
       losses = {k:v for k,v in positions.items() 
                 if v.get('status') in ('settled','unwound','UNHEDGED_POLY','UNHEDGED_KALSHI')
                 and v.get('realized_pnl', 0) < 0}
       print(f'Total positions: {len(positions)}, Loss-bearing: {len(losses)}')
       for tid, pos in sorted(losses.items(), key=lambda x: x[1].get('realized_pnl',0)):
           print(f'  {tid}: {pos.get(\"asset\")} status={pos.get(\"status\")} pnl=\${pos.get(\"realized_pnl\",0):.4f} pair_cost={pos.get(\"pair_cost\",\"?\")}')
   "
   ```

2. **Check AWS position data** if local is stale:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'curl -sS http://localhost:8080/api/v1/positions/authoritative | python3 -m json.tool'
   ```

3. **Analyze unwind events** from bot logs:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo journalctl -u sigma-bot --since "24 hours ago" --no-pager | grep -i "unwind\|one-sided\|retry.*fail\|loss.*registered" | tail -30'
   ```

4. **Check circuit breaker state**:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'cat /opt/polymarket-bot/data/halt_state.json 2>/dev/null || echo "No halt state file"'
   ```

5. **Cross-reference with rejection data** — were losses preceded by repeated retries?
   ```bash
   .venv/bin/python -c "
   import json
   from pathlib import Path
   logs = sorted(Path('data/logs').glob('rejections_*.jsonl'))
   if logs:
       retry_gates = ['retry_failed','one_sided_fill','unwind']
       for line in logs[-1].read_text().strip().split('\n')[-100:]:
           if line:
               rec = json.loads(line)
               if any(g in rec.get('gate','') for g in retry_gates):
                   print(f'{rec[\"ts\"]} {rec[\"asset\"]} gate={rec[\"gate\"]} detail={rec.get(\"detail\",\"\")[:60]}')
   "
   ```

6. **Categorize losses** into root causes:
   - **Unwind cost**: one-sided fill → retry → unwind at worse price
   - **Fee slippage**: actual pair_cost exceeded pre-trade estimate after buffer/fill
   - **Stale price**: WS price was stale, real book had moved
   - **Thin book**: insufficient depth at execution time
   - **Platform error**: API timeout or rejection

7. **Summarize findings** with per-category loss totals and recommendations.

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | no | recent | Optional trade ID range, asset filter, or time window. |

## Expected Output
- Loss breakdown by trade ID and root cause category.
- Total loss per category.
- Specific recommendations for each category.

## Verification
- Cross-check findings against position records and service logs.
- Ensure all loss-bearing trades are accounted for.

## Rollback
Not applicable (read-only investigative workflow).

## Related Skills
- [audit-positions](../audit-positions/SKILL.md)
- [circuit-breaker-status](../circuit-breaker-status/SKILL.md)
- [debug-liquidity](../debug-liquidity/SKILL.md)
