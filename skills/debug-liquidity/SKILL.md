---
name: debug-liquidity
description: Diagnose orderbook depth and fill-probability issues using scanner logs, orderbook recordings, and rejection data. Use when opportunities are skipped or unwinds spike.
context: fork
allowed-tools: Read, Grep, Bash(.venv/bin/python *), Bash(ssh *)
---

# Debug Liquidity

## Purpose
Investigate whether insufficient depth, stale prices, or thin books are blocking profitable execution or causing excessive unwinds.

## Context
- References: [architecture](../_context/architecture.md), [known-issues](../_context/known-issues.md)
- Security: never inspect secrets files.
- Key files: `agents/market_maker/cross_platform_scanner.py` (skip gates), `agents/services/orderbook_recorder.py` (book snapshots), `agents/services/rejection_logger.py` (gate rejections).

## Steps

1. **Check recent rejection patterns** — identify which gates are rejecting most:
   ```bash
   cd /Users/rotemazriel/Trading/prediction-market-arbitrage-main
   # Find most recent rejection log
   ls -la data/logs/rejections_*.jsonl 2>/dev/null | tail -3
   ```
   ```bash
   # Count rejections by gate
   .venv/bin/python -c "
   import json
   from collections import Counter
   from pathlib import Path
   logs = sorted(Path('data/logs').glob('rejections_*.jsonl'))
   if not logs:
       print('No rejection logs found')
   else:
       gates = Counter()
       for f in logs[-3:]:
           for line in f.read_text().strip().split('\n'):
               if line:
                   gates[json.loads(line).get('gate', 'unknown')] += 1
       for gate, count in gates.most_common(20):
           print(f'{gate}: {count}')
   "
   ```

2. **Analyze orderbook depth** from recordings (if available):
   ```bash
   ls -la data/orderbook_recordings/*.jsonl 2>/dev/null | tail -3
   ```
   ```bash
   .venv/bin/python -c "
   import json
   from pathlib import Path
   files = sorted(Path('data/orderbook_recordings').glob('*.jsonl'))
   if not files:
       print('No orderbook recordings found')
   else:
       for line in files[-1].read_text().strip().split('\n')[-5:]:
           rec = json.loads(line)
           print(f'Trade {rec.get(\"trade_id\")}: Poly asks depth={rec.get(\"poly_book\",{}).get(\"total_ask_depth\")}, Kalshi depth={rec.get(\"kalshi_book\",{}).get(\"total_depth\")}')
   "
   ```

3. **Check scanner skip stats** from VM logs (if running on AWS):
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo journalctl -u sigma-bot --since "1 hour ago" --no-pager | grep -i "skip\|thin\|depth\|abort\|stale" | tail -30'
   ```

4. **Filter by asset/window** if `$ARGUMENTS` specifies a target:
   ```bash
   .venv/bin/python -c "
   import json
   from pathlib import Path
   logs = sorted(Path('data/logs').glob('rejections_*.jsonl'))
   if logs:
       asset_filter = '$ARGUMENTS' or 'BTC'
       for line in logs[-1].read_text().strip().split('\n'):
           if line:
               rec = json.loads(line)
               if rec.get('asset','').upper() == asset_filter.upper():
                   print(f'{rec[\"ts\"]} gate={rec[\"gate\"]} pair_cost={rec.get(\"pair_cost\")} detail={rec.get(\"detail\",\"\")[:80]}')
   "
   ```

5. **Assess whether issue is platform-specific**:
   - Poly depth issues: check `poly_book.total_ask_depth` in orderbook recordings
   - Kalshi depth issues: check `kalshi_book.total_depth` in orderbook recordings
   - Stale price issues: check `max_price_age_seconds` config (default 60s)

6. **Recommend mitigations** based on findings:
   - Thin Poly books → increase `poly_fill_buffer_cents` or tighten `max_pair_cost`
   - Thin Kalshi books → increase `kalshi_fill_buffer_cents`
   - Stale prices → check WS connectivity, consider reducing `max_price_age_seconds`
   - High skip rate → check if `min_profit_percent` or `max_pair_cost` are too restrictive

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | no | - | Optional asset name or settlement window to filter on. |

## Expected Output
- Rejection gate frequency breakdown.
- Orderbook depth summary (if recordings available).
- Platform-specific diagnosis.
- Actionable recommendations.

## Verification
- Re-run rejection analysis after applying mitigations to confirm reduced skip rate.

## Rollback
Not applicable (read-only diagnostic workflow).

## Related Skills
- [investigate-losses](../investigate-losses/SKILL.md)
- [tail-logs](../tail-logs/SKILL.md)
- [tune-parameters](../tune-parameters/SKILL.md)
