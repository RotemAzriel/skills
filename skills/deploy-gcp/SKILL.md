---
name: deploy-aws
description: Deploy committed code to the production AWS Dublin VM and restart sigma services safely. Use when code and tests are ready for production rollout.
disable-model-invocation: true
allowed-tools: Bash(ssh *), Bash(scp *), Bash(rsync *), Read, Grep
---

# Deploy AWS

## Purpose
Deploy repository changes to the production VM (`ubuntu@52.48.230.234`) and verify bot/dashboard service health after restart.

## Context
- References: [architecture](../_context/architecture.md), [conventions](../_context/conventions.md), [api-reference](../_context/api-reference.md), [known-issues](../_context/known-issues.md)
- Security: never read or modify `.env` or `config/kalshi_key.pem`.
- Runtime policy: systemd-first (`sigma-bot`, `sigma-dashboard`), screen only as fallback.
- Host: `ubuntu@52.48.230.234`, key `~/.ssh/sigma-soak-dublin-key.pem`, codebase `/opt/polymarket-bot/`.

## Steps
1. Run local pre-deploy checks:
   ```bash
   /Users/rotemazriel/Trading/prediction-market-arbitrage-main/.claude/skills/deploy-gcp/scripts/pre-deploy-check.sh
   ```
2. Confirm intended diff and commit state:
   ```bash
   cd /Users/rotemazriel/Trading/prediction-market-arbitrage-main
   git status
   ```
3. Deploy update package via SCP and restart services:
   ```bash
   cd /Users/rotemazriel/Trading/prediction-market-arbitrage-main
   # Quick patch: tar changed files and copy to remote
   tar czf /tmp/deploy.tar.gz --exclude=".env" --exclude="config/kalshi_key.pem" \
     --exclude=".venv" --exclude="node_modules" --exclude="*.pyc" \
     agents/ scripts/ config/ dashboard/
   scp -i ~/.ssh/sigma-soak-dublin-key.pem /tmp/deploy.tar.gz ubuntu@52.48.230.234:/tmp/
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'cd /opt/polymarket-bot && sudo tar xzf /tmp/deploy.tar.gz && sudo systemctl restart sigma-bot sigma-dashboard'
   ```
4. Verify remote systemd service state:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo systemctl status sigma-bot sigma-dashboard --no-pager'
   ```
5. Verify recent bot and dashboard logs:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo journalctl -u sigma-bot -n 80 --no-pager; echo "-----"; sudo journalctl -u sigma-dashboard -n 80 --no-pager'
   ```
6. Verify dashboard health endpoint on VM:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'curl -sS http://localhost:8080/api/v1/health'
   ```

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | no | - | Optional deploy note (for operator context only). |

## Expected Output
- Deploy command completes without fatal errors.
- `sigma-bot` and `sigma-dashboard` report active/running.
- Recent logs show startup and no immediate crash loop.
- Dashboard health endpoint returns healthy status JSON.

## Verification
1. SCP + SSH extraction exits successfully.
2. `systemctl status` shows both services active.
3. Bot logs show current startup sequence and no continuous fatal exceptions.
4. Dashboard health endpoint responds with `status: healthy`.

## Rollback
1. SSH into VM:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234
   ```
2. Roll back repository on VM:
   ```bash
   cd /opt/polymarket-bot
   git log --oneline -n 10
   sudo git checkout <previous-good-commit>
   ```
3. Restart services and re-check logs:
   ```bash
   sudo systemctl restart sigma-bot sigma-dashboard
   sudo journalctl -u sigma-bot -n 50 --no-pager
   ```

## Related Skills
- [quick-patch](../quick-patch/SKILL.md)
- [check-bot-health](../check-bot-health/SKILL.md)
- [check-dashboard](../check-dashboard/SKILL.md)
- [run-tests](../run-tests/SKILL.md)
