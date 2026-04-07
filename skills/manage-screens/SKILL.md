---
name: manage-screens
description: Manage legacy GNU screen sessions on the AWS Dublin VM when systemd services are unavailable. Use as fallback-only operations.
disable-model-invocation: true
allowed-tools: Bash(ssh *), Read
---

# Manage Screens

## Purpose
Handle legacy `screen` sessions for emergency fallback process control when systemd services are unavailable or broken.

## Context
- References: [conventions](../_context/conventions.md), [known-issues](../_context/known-issues.md)
- Security: never access `.env` or `config/kalshi_key.pem`.
- Policy: **systemd is primary** (`sigma-bot`, `sigma-dashboard`). Use screen only if systemd path is broken.
- Screen naming: `bot` (root) for trading bot, `dashboard` (user) for dashboard.

## Steps

1. **List existing screen sessions** on VM:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo screen -ls; echo "---USER---"; screen -ls'
   ```

2. **Start bot screen** (fallback — only if `sigma-bot` service is broken):
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo screen -dmS bot bash -c "cd /opt/polymarket-bot && source .venv/bin/activate && python3 scripts/deploy/run_cross_platform.py --config-preset PHASE_1 --live --hours 4 >> cross_platform.log 2>&1"'
   ```

3. **Start dashboard screen** (fallback — only if `sigma-dashboard` is broken):
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'screen -dmS dashboard bash -c "cd /opt/polymarket-bot && source .venv/bin/activate && uvicorn dashboard.backend.app.main:app --host 0.0.0.0 --port 8080 >> dashboard.log 2>&1"'
   ```

4. **Stop screen sessions**:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo screen -S bot -X quit 2>/dev/null; screen -S dashboard -X quit 2>/dev/null; echo "Screens stopped"'
   ```

5. **Attach to screen** (interactive debugging — requires interactive SSH session):
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234
   # Then inside SSH:
   # sudo screen -r bot        # attach to bot
   # screen -r dashboard       # attach to dashboard
   # Ctrl+A, D to detach
   ```

6. **Migrate back to systemd** as soon as possible:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo screen -S bot -X quit 2>/dev/null; screen -S dashboard -X quit 2>/dev/null; sudo systemctl restart sigma-bot sigma-dashboard; sudo systemctl status sigma-bot sigma-dashboard --no-pager'
   ```

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | no | list | Action: `list`, `start`, `stop`, or `restart`. |

## Expected Output
- Screen session inventory or confirmed action result.
- Process health verification after start/restart.

## Verification
1. `screen -ls` shows expected sessions.
2. Bot log shows activity: `tail -20 /opt/polymarket-bot/cross_platform.log`.
3. Dashboard responds: `curl -sS http://localhost:8080/api/v1/health`.

## Rollback
- Return control to systemd services as soon as possible:
  `sudo systemctl restart sigma-bot sigma-dashboard`

## Related Skills
- [deploy-gcp](../deploy-gcp/SKILL.md)
- [check-bot-health](../check-bot-health/SKILL.md)
- [tail-logs](../tail-logs/SKILL.md)
