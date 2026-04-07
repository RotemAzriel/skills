---
name: aws-ssh-tunnel
description: Open and validate SSH tunnels to reach AWS Dublin VM services from local development. Use for dashboard access and remote debugging.
context: fork
allowed-tools: Bash(ssh *), Bash(curl *), Read
---

# AWS SSH Tunnel

## Purpose
Create a stable tunnel path from local machine to VM service ports for observability and diagnostics.

## Context
- References: [api-reference](../_context/api-reference.md), [conventions](../_context/conventions.md)
- Security: never access `.env` or `config/kalshi_key.pem`, and never expose credentials in command history/output.
- AWS: Region `eu-west-1` (Dublin), Instance ID `i-084c323371e9923e4`, IP `52.48.230.234`.
- SSH Key: `~/.ssh/sigma-soak-dublin-key.pem`

## Steps

1. **Verify SSH key exists**:
   ```bash
   ls -la ~/.ssh/sigma-soak-dublin-key.pem
   ```

2. **Start SSH port forward** (dashboard access on localhost:8081):
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem -L 8081:localhost:8080 -N ubuntu@52.48.230.234 &
   ```
   This runs in background — use `kill %1` or `lsof -ti:8081 | xargs kill` to stop.

3. **Verify tunnel** is working:
   ```bash
   # Wait 3 seconds for tunnel to establish
   sleep 3
   curl -sS http://localhost:8081/api/v1/health
   ```

4. **Alternative: tunnel on same port 8080** (if you want direct-access without port mapping):
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem -L 8080:localhost:8080 -N ubuntu@52.48.230.234 &
   # Or use the deploy script helper:
   bash scripts/deploy/deploy_aws_dashboard.sh tunnel
   ```

5. **Custom port mapping** if `$ARGUMENTS` specifies different ports:
   - Format: `REMOTE_PORT->LOCAL_PORT` (e.g., `8080->8082`)
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem -L LOCAL_PORT:localhost:REMOTE_PORT -N ubuntu@52.48.230.234 &
   ```

6. **Start local frontend** (optional, for full dashboard access):
   ```bash
   cd /Users/rotemazriel/Trading/prediction-market-arbitrage-main/dashboard/frontend
   npm run dev
   # Frontend at http://localhost:5173 proxies API calls to localhost:8080
   ```

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | no | 8080->8081 | Optional `REMOTE->LOCAL` port mapping. |

## Expected Output
- Active local tunnel with verified endpoint connectivity.
- Health endpoint responds via local forwarded port.

## Verification
1. `curl http://localhost:8081/api/v1/health` returns valid JSON.
2. `curl http://localhost:8081/api/v1/metrics/current` returns metrics.
3. Tunnel process is running (check with `jobs` or `ps aux | grep ssh`).

## Rollback
- Kill tunnel process: `kill %1` (if backgrounded) or Ctrl+C.
- Release local port: `lsof -ti:8081 | xargs kill` if port is stuck.

## Related Skills
- [check-dashboard](../check-dashboard/SKILL.md)
- [check-bot-health](../check-bot-health/SKILL.md)
- [deploy-dashboard](../deploy-dashboard/SKILL.md)
