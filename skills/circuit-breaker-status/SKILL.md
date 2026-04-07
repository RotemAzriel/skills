---
name: circuit-breaker-status
description: Inspect trading halt and circuit-breaker state from services, logs, and persisted tracker data. Use when trading pauses unexpectedly.
context: fork
allowed-tools: Bash(ssh *), Bash(curl *), Read, Grep
---

# Circuit Breaker Status

## Purpose
Determine whether trading is blocked by circuit breaker or halt conditions and gather evidence for operator decisions. The `TradingHaltManager` in `agents/services/trading_halt_manager.py` controls all halt logic.

## Context
- References: [known-issues](../_context/known-issues.md), [architecture](../_context/architecture.md)
- Security: never inspect `.env` or `config/kalshi_key.pem`.
- Halt state persists across restarts in `data/halt_state.json`.
- Dashboard exposes halt info at `GET /api/v1/bot/status` and approval at `POST /api/v1/halt/approve`.

## Halt Types Reference

| HaltType | Action | Threshold | Trigger |
|---|---|---|---|
| `circuit_breaker` | HALT_AND_WAIT | $5 cumulative loss | Loss limit exceeded |
| `consecutive_losses` | HALT_AND_WAIT | 5 trades | Systematic issue pattern |
| `unexpected_position` | HALT_AND_WAIT | 1 position | Orphaned/unhedged exposure |
| `high_drawdown` | HALT_AND_WAIT | $3 from peak | P&L drawdown |
| `execution_error` | HALT_AND_WAIT | 5 consecutive | API/connectivity issue |
| `stale_prices` | HALT_AND_WAIT | 180s no update | Data feed dead |
| `balance_critical` | ALERT_ONLY | 25% ratio | Balance imbalance |
| `ws_disconnect` | ALERT_ONLY | 120s | WebSocket down |
| `manual_hold` | HALT_AND_WAIT | — | Operator requested |

## Steps

### 1. Check Persistent Halt State File
```bash
ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
  'cat /opt/polymarket-bot/data/halt_state.json 2>/dev/null || echo "No halt state file"'
```
Parse output: if `active_halts` is non-empty, trading is halted. Each entry has `halt_type`, `reason`, `triggered_at`, `approval_code`.

### 2. Query Dashboard API
```bash
ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
  'curl -s http://localhost:8080/api/v1/bot/status | python3 -m json.tool'
```
Look for `halt_manager` section showing active halts and `is_halted` flag.

### 3. Search Service Logs for Halt Events
```bash
ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
  'sudo journalctl -u sigma-bot --since "1 hour ago" --no-pager | grep -iE "halt|circuit|emergency|approval_code|resume"'
```

### 4. Check for Specific Halt Triggers
Based on halt type found, gather supporting evidence:
- **circuit_breaker**: Check recent P&L in `data/positions/` and trade logs
- **consecutive_losses**: Count recent losing trades in logs
- **unexpected_position**: Run `audit-positions` skill to reconcile
- **stale_prices**: Check last price update timestamps in logs
- **execution_error**: Search for API error patterns in recent logs

### 5. Resume Halted Trading (if approved by operator)
Requires the 6-character hex `approval_code` from the halt state:
```bash
# Via dashboard API:
ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
  'curl -X POST http://localhost:8080/api/v1/halt/approve -H "Content-Type: application/json" -d "{\"approval_code\": \"<CODE>\"}"'
```
**CRITICAL**: Never approve resume without explicit human confirmation. Present findings and wait for operator decision.

### 6. Summarize Findings
Report format:
```
CIRCUIT BREAKER STATUS
======================
Halted: YES/NO
Active Halts: <count>
  - <halt_type>: <reason> (triggered <timestamp>, code: <code>)
Recent Halt Events: <summary from logs>
Recommendation: <wait/approve/investigate further>
```

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | no | current | Optional: `approve <code>` to resume, or time range for log search. |

## Expected Output
- Current halt/circuit status with all active halts listed.
- Supporting log evidence for each active halt.
- Approval codes shown (for operator to decide on resume).

## Verification
- `halt_state.json` contents match dashboard API response.
- Service logs corroborate the halt reason.
- After resume: verify trading cycles restart in logs.

## Rollback
Not applicable (read-only status workflow; resume is operator-approved action).

## Related Skills
- [check-bot-health](../check-bot-health/SKILL.md)
- [audit-positions](../audit-positions/SKILL.md)
- [investigate-losses](../investigate-losses/SKILL.md)
- [tail-logs](../tail-logs/SKILL.md)
