---
name: check-dashboard
description: Validate dashboard backend and frontend connectivity for local and AWS Dublin workflows. Use when observability appears stale or unreachable.
context: fork
allowed-tools: Bash(ssh *), Bash(curl *), Bash(npm *), Read, Grep
---

# Check Dashboard

## Purpose
Confirm dashboard service health, API responsiveness, and access path via tunnel/local frontend.

## Context
- References: [architecture](../_context/architecture.md), [api-reference](../_context/api-reference.md), [known-issues](../_context/known-issues.md)
- Security: never access `.env` or `config/kalshi_key.pem`.
- systemd service is primary runtime on AWS Dublin.

## Steps
1. Verify dashboard service status on VM:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo systemctl status sigma-dashboard --no-pager'
   ```
2. Verify backend health and metrics endpoints on VM:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'curl -sS http://localhost:8080/api/v1/health && echo && curl -sS http://localhost:8080/api/v1/metrics/current'
   ```
3. Start SSH tunnel for interactive frontend access (background process):
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem -L 8081:localhost:8080 -N ubuntu@52.48.230.234 &
   # Or use the deploy script: bash scripts/deploy/deploy_aws_dashboard.sh tunnel
   ```
4. With tunnel active, verify proxied backend:
   ```bash
   curl -sS http://localhost:8081/api/v1/health
   ```
5. Start local frontend if needed:
   ```bash
   cd /Users/rotemazriel/Trading/prediction-market-arbitrage-main/dashboard/frontend
   npm run dev
   ```

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | no | health | `health`, `tunnel`, or `frontend`. |

## Expected Output
- Dashboard service status and health JSON.
- Valid metrics payload from backend.
- Working local tunnel and frontend route when requested.

## Verification
1. `sigma-dashboard` is active.
2. Health endpoint returns `status: healthy`.
3. Metrics endpoint responds with structured state payload.
4. Local tunnel endpoint responds on `localhost:8081`.

## Rollback
Not applicable (read-only checks, local tunnel, and local frontend run).

## Related Skills
- [aws-ssh-tunnel](../gcp-ssh-tunnel/SKILL.md)
- [check-bot-health](../check-bot-health/SKILL.md)
- [tail-logs](../tail-logs/SKILL.md)
