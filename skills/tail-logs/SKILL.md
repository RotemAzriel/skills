---
name: tail-logs
description: Stream and interpret production bot and dashboard logs on AWS Dublin in real time. Use for live monitoring and immediate incident analysis.
context: fork
allowed-tools: Bash(ssh *), Read, Grep
---

# Tail Logs

## Purpose
Continuously stream runtime logs and identify early warning patterns during deploys, incidents, or live monitoring windows.

## Context
- References: [architecture](../_context/architecture.md), [known-issues](../_context/known-issues.md)
- Security: never request secret file contents.
- systemd logs are canonical; file tails are fallback.

## Steps
1. Follow bot service logs:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo journalctl -u sigma-bot -f --no-pager'
   ```
2. In a second terminal, follow dashboard logs:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo journalctl -u sigma-dashboard -f --no-pager'
   ```
3. Run targeted grep scan for failure signatures:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo journalctl -u sigma-bot --since "30 minutes ago" --no-pager | egrep -i "error|exception|critical|unwind|circuit|disconnect" || true'
   ```
4. If service logs are unavailable, use fallback file tail:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'tail -n 120 -f /opt/polymarket-bot/cross_platform.log'
   ```

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | no | sigma-bot | Optional target (`sigma-bot`, `sigma-dashboard`, `file`). |

## Expected Output
- Continuous log stream from requested source.
- Extracted warnings/errors for incident triage.

## Verification
1. Streaming command remains connected and updates in real time.
2. Filtered scan returns either no matches or specific actionable lines.

## Rollback
Not applicable (read-only skill).

## Related Skills
- [check-bot-health](../check-bot-health/SKILL.md)
- [check-dashboard](../check-dashboard/SKILL.md)
- [deploy-gcp](../deploy-gcp/SKILL.md)
