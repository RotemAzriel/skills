---
name: deploy-dashboard
description: Deploy dashboard backend/frontend updates to the AWS Dublin VM and verify dashboard service health. Use for observability UI/API rollout.
disable-model-invocation: true
allowed-tools: Bash(scp *), Bash(ssh *), Bash(npm *), Read, Grep
---

# Deploy Dashboard

## Purpose
Deploy dashboard-specific changes safely with service-level verification. Supports backend-only, frontend-only, or combined deploys.

## Context
- References: [api-reference](../_context/api-reference.md), [conventions](../_context/conventions.md)
- Security: never access `.env` or `config/kalshi_key.pem`.
- Architecture: FastAPI backend (port 8080) serves built React/Vite frontend as static files in production.
- Service: `sigma-dashboard` systemd unit on AWS Dublin.

## Steps

1. **Pre-deploy: build frontend** (if frontend changes are included):
   ```bash
   cd /Users/rotemazriel/Trading/prediction-market-arbitrage-main/dashboard/frontend
   npm install && npm run build
   ```

2. **Run local tests** to validate backend changes:
   ```bash
   cd /Users/rotemazriel/Trading/prediction-market-arbitrage-main
   .venv/bin/python -m pytest tests/ -q --tb=short
   ```

3. **Determine scope** from `$ARGUMENTS` (default: `both`):
   - `backend` → only `dashboard/backend/`
   - `frontend` → only `dashboard/frontend/dist/`
   - `both` → both directories

4. **Package and upload** changed files via SCP:
   ```bash
   cd /Users/rotemazriel/Trading/prediction-market-arbitrage-main
   tar czf /tmp/dashboard-deploy.tar.gz dashboard/backend/ dashboard/frontend/dist/
   scp -i ~/.ssh/sigma-soak-dublin-key.pem /tmp/dashboard-deploy.tar.gz ubuntu@52.48.230.234:/tmp/
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'cd /opt/polymarket-bot && sudo tar xzf /tmp/dashboard-deploy.tar.gz'
   ```

5. **Restart dashboard service**:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo systemctl restart sigma-dashboard'
   ```

6. **Verify service and endpoints**:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo systemctl status sigma-dashboard --no-pager && curl -sS http://localhost:8080/api/v1/health && echo && curl -sS http://localhost:8080/api/v1/metrics/current'
   ```

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | no | both | Scope: `backend`, `frontend`, or `both`. |

## Expected Output
- `sigma-dashboard` reports active/running.
- `/api/v1/health` returns `status: healthy`.
- `/api/v1/metrics/current` returns structured JSON.

## Verification
1. `systemctl status sigma-dashboard` → active (running).
2. Health endpoint returns valid JSON with healthy status.
3. Metrics endpoint responds with current data.
4. If tunnel is active, verify from local machine: `curl http://localhost:8081/api/v1/health`.

## Rollback
1. SSH into VM and revert dashboard code:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'cd /opt/polymarket-bot && sudo git checkout -- dashboard/'
   ```
2. Restart service:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo systemctl restart sigma-dashboard'
   ```
3. Re-verify health endpoint.

## Related Skills
- [check-dashboard](../check-dashboard/SKILL.md)
- [deploy-gcp](../deploy-gcp/SKILL.md)
- [gcp-ssh-tunnel](../gcp-ssh-tunnel/SKILL.md)
