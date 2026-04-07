---
name: audit-positions
description: Reconcile open position state across tracker files, dashboard API, and platform-facing scripts. Use after incidents, unwinds, or before phase changes.
context: fork
allowed-tools: Bash(ssh *), Bash(.venv/bin/python *), Read, Grep
---

# Audit Positions

## Purpose
Validate that bot position state is internally consistent and that blocking/unhedged states are correctly surfaced before further trading actions.

## Context
- References: [architecture](../_context/architecture.md), [conventions](../_context/conventions.md), [known-issues](../_context/known-issues.md)
- Security: never access credential files.
- Position tracker artifacts are authoritative for bot state.

## Steps
1. Inspect authoritative position JSON on VM:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'python3 /opt/polymarket-bot/scripts/positions/scan_positions.py 2>/dev/null || cat /opt/polymarket-bot/data/positions/arb_positions.json | python3 -m json.tool | tail -60'
   ```
2. Query dashboard authoritative positions endpoint:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'curl -sS http://localhost:8080/api/v1/positions/authoritative'
   ```
3. Run local position scan script (if environment is configured):
   ```bash
   cd /Users/rotemazriel/Trading/prediction-market-arbitrage-main
   .venv/bin/python scripts/positions/scan_positions.py
   ```
4. Run API-based position probe:
   ```bash
   cd /Users/rotemazriel/Trading/prediction-market-arbitrage-main
   .venv/bin/python scripts/positions/get_positions_with_api.py
   ```
5. Flag any active blocking statuses for operator action:
   - `PENDING_POLY`
   - `PENDING_KALSHI`
   - `UNHEDGED_POLY`
   - `UNHEDGED_KALSHI`

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | no | latest | Optional trade ID, asset, or settlement window filter. |

## Expected Output
- Snapshot of authoritative position records.
- Endpoint and script-level consistency check results.
- Explicit list of unresolved blocking/unhedged positions.

## Verification
1. Position file and API output are both retrievable.
2. Trade IDs and statuses align across sources.
3. Any mismatch is captured with exact trade IDs for follow-up.

## Rollback
Not applicable (read-only auditing workflow).

## Related Skills
- [investigate-losses](../investigate-losses/SKILL.md)
- [check-bot-health](../check-bot-health/SKILL.md)
- [circuit-breaker-status](../circuit-breaker-status/SKILL.md)
