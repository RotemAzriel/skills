---
name: optimize-strategy
description: Research and propose strategy optimizations based on rejection data, fill rates, config analysis, and market conditions.
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Bash(find *), Bash(cat *), Bash(python3 *)
---

# Optimize Strategy

## Purpose
Analyze current strategy parameters, execution data, and market conditions to propose evidence-based optimizations. All changes require human approval before deployment.

## Context
- References: [architecture](../_context/architecture.md), [fee-structure](../_context/fee-structure.md), [conventions](../_context/conventions.md)
- Security: never access `.env` or `config/kalshi_key.pem`.
- Config presets: `config/live_test_config.py` — `LiveTestConfig` with presets PHASE_1 through SCALED_2.
- Key strategy files:
  - `agents/strategies/` — arbitrage strategy logic
  - `agents/services/live_trader.py` — order execution
  - `agents/market_maker/cross_platform_scanner.py` — opportunity scanning
  - `agents/connectors/` — platform API connectors

## Steps

### 1. Read Current Configuration
```bash
cat config/live_test_config.py
```
Note current preset values: min_edge, fill_buffer tiers, max_contracts, scan_interval, max_price_age_seconds.

### 2. Analyze Rejection Patterns
Run `analyze-performance` skill or read rejection data directly:
- What percentage of scanned opportunities pass filters?
- What's the primary rejection reason?
- Are rejections concentrated on one platform?

### 3. Evaluate Fill Buffer Effectiveness
Read tiered fill buffer configuration and actual fill rates:
- Are buffers too conservative (missing opportunities)?
- Are buffers too aggressive (causing partial fills/losses)?
- Is the retry-before-unwind mechanism working?

### 4. Assess Spread & Edge Thresholds
- Current `min_edge` vs actual captured edges
- Distribution of edge sizes in recent opportunities
- Fee-adjusted net edge after Polymarket (~2%) and Kalshi (tiered) fees

### 5. Review Execution Timing
- Scan-to-execution latency from logs
- `max_price_age_seconds` effectiveness
- Orderbook stale price rejection frequency

### 6. Kelly Criterion Shadow Analysis
If Kelly shadow mode data is available in logs:
- Compare Kelly-suggested sizes vs fixed sizes
- Estimate P&L improvement from Kelly sizing

### 7. Propose Optimizations
**CRITICAL**: Present proposals only — never modify config without human approval.

```
STRATEGY OPTIMIZATION PROPOSALS
=================================
Current Preset: <name>
Analysis Period: <date range>

PROPOSAL 1: <title>
  Current: <parameter> = <value>
  Proposed: <parameter> = <new_value>
  Rationale: <evidence-based reasoning>
  Expected Impact: <quantified estimate>
  Risk: <potential downsides>

PROPOSAL 2: ...

IMPLEMENTATION PLAN:
1. Update config preset in live_test_config.py
2. Run tests: pytest tests/ -x -q
3. Deploy via deploy-gcp or quick-patch
4. Monitor for N hours with current positions
5. Rollback trigger: <criteria>
```

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | no | full analysis | Optional: `focus=<fills|edge|timing|kelly>` to narrow scope. |

## Expected Output
- Evidence-based optimization proposals with quantified rationale.
- Implementation plan with rollback criteria.

## Verification
- Proposals reference actual data (not assumptions).
- All referenced config parameters exist in `LiveTestConfig`.
- Implementation plan includes test and monitoring steps.

## Rollback
Not applicable (read-only skill).

## Related Skills
- [analyze-performance](../analyze-performance/SKILL.md)
- [tune-parameters](../tune-parameters/SKILL.md)
- [debug-liquidity](../debug-liquidity/SKILL.md)
- [investigate-losses](../investigate-losses/SKILL.md)
