---
name: analyze-performance
description: Analyze recent trading performance from logs, position data, and rejection records. Produces actionable metrics and trend analysis.
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Bash(find *), Bash(cat *), Bash(wc *), Bash(python3 *), Bash(sort *), Bash(awk *)
---

# Analyze Performance

## Purpose
Compile and analyze trading performance data from local data files and production logs. Identify trends, issues, and optimization opportunities.

## Context
- References: [architecture](../_context/architecture.md), [fee-structure](../_context/fee-structure.md), [known-issues](../_context/known-issues.md)
- Security: never access `.env` or `config/kalshi_key.pem`.
- Key data locations:
  - `data/positions/` — position records (JSON)
  - `data/live_trades/` — executed trade logs
  - `data/paper_trades/` — paper trading results
  - `data/logs/` — application logs with rejection data
  - `data/orderbook_recordings/` — depth snapshots
  - `data/monitoring/` — health and metric data

## Steps

### 1. Gather Recent Trade Data
```bash
# Find recent position files
find data/positions/ -name "*.json" -mtime -7 | sort
find data/live_trades/ -name "*.json" -mtime -7 | sort

# Count recent trades
find data/live_trades/ -name "*.json" -mtime -1 | wc -l
```

### 2. Analyze P&L
Read position files and calculate:
- Gross P&L per trade
- Net P&L after fees (Polymarket: ~2% taker; Kalshi: tiered, see fee-structure.md)
- Win rate (winning trades / total trades)
- Average win size vs average loss size

### 3. Analyze Rejection Data
```bash
# Search logs for rejections
grep -r "rejected\|REJECT\|fill_rate\|unfilled" data/logs/ | tail -50

# Scanner skip stats
grep -r "skip\|filtered\|below_threshold" data/logs/ | tail -30
```
Categorize rejections: price moved, insufficient liquidity, stale price, timeout.

### 4. Analyze Fill Rates
```bash
# Look for fill buffer and execution data
grep -r "fill_buffer\|partial_fill\|complete_fill" data/logs/ | tail -30
```
Calculate: fill rate by platform, fill rate by asset, average slippage.

### 5. Analyze Orderbook Depth
```bash
# Recent orderbook recordings
find data/orderbook_recordings/ -name "*.json" -mtime -3 | head -10
```
Check: average spread, depth at best price, depth within 2 ticks.

### 6. Compile Performance Report
```
TRADING PERFORMANCE REPORT
===========================
Period: <date range>
Total Trades: <N>
Win Rate: <X%>
Gross P&L: $<X.XX>
Net P&L (after fees): $<X.XX>
Average Win: $<X.XX>  |  Average Loss: $<X.XX>
Profit Factor: <wins / losses>

REJECTION ANALYSIS
  Total Rejections: <N>
  By Cause: price_moved=<N>, low_liquidity=<N>, stale=<N>, timeout=<N>
  Fill Rate: <X%>

PLATFORM BREAKDOWN
  Polymarket: <trades>, <P&L>, <fill_rate>
  Kalshi: <trades>, <P&L>, <fill_rate>

TRENDS
  - <trend observations>

RECOMMENDATIONS
  - <actionable suggestions>
```

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | no | 7 days | Optional: `days=<N>`, `asset=<BTC|ETH>`, `platform=<poly|kalshi>`. |

## Expected Output
- Comprehensive performance report with metrics, trends, and recommendations.

## Verification
- P&L figures cross-reference with position data.
- Trade counts match between logs and position files.

## Rollback
Not applicable (read-only skill).

## Related Skills
- [investigate-losses](../investigate-losses/SKILL.md)
- [debug-liquidity](../debug-liquidity/SKILL.md)
- [optimize-strategy](../optimize-strategy/SKILL.md)
- [audit-positions](../audit-positions/SKILL.md)
