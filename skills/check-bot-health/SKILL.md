---
name: check-bot-health
description: Perform a read-only health assessment of the production bot runtime, services, and feed signals on AWS Dublin. Use for incident triage and routine checks.
context: fork
allowed-tools: Bash(ssh *), Bash(curl *), Read, Grep
---

# Check Bot Health

## Purpose
Run a fast health bundle to confirm process state, log freshness, and basic runtime safety indicators.

## Context
- References: [architecture](../_context/architecture.md), [conventions](../_context/conventions.md), [known-issues](../_context/known-issues.md)
- Security: never access `.env` or `config/kalshi_key.pem`.
- This is a read-only diagnostic skill.

## Steps
1. Confirm service status:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo systemctl status sigma-bot sigma-dashboard --no-pager'
   ```
2. Pull recent bot logs and look for fatal patterns:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo journalctl -u sigma-bot -n 120 --no-pager'
   ```
3. Check heartbeat-level dashboard health from VM:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'curl -sS http://localhost:8080/api/v1/health && echo && curl -sS http://localhost:8080/api/v1/health/detailed'
   ```
4. Check bot status endpoint:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'curl -sS http://localhost:8080/api/v1/bot/status'
   ```
5. Inspect recent warnings/errors in service logs:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo journalctl -u sigma-bot --since "15 minutes ago" --no-pager | egrep -i "error|exception|critical|unwind|circuit" || true'
   ```

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | no | 15m | Optional lookback window for log inspection. |

## Expected Output
- Clear status of `sigma-bot` and `sigma-dashboard`.
- Recent log snapshot with critical/error signal summary.
- Dashboard and bot API health/status response payloads.

## Verification
1. Service status commands return without SSH or permission failures.
2. API health responses are valid JSON.
3. Log scan captures either clean output or actionable error lines.

## Rollback
Not applicable (read-only skill).

## Related Skills
- [tail-logs](../tail-logs/SKILL.md)
- [check-dashboard](../check-dashboard/SKILL.md)
- [circuit-breaker-status](../circuit-breaker-status/SKILL.md)
