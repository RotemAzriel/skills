---
name: backup-restore
description: Perform controlled backup and restore procedures for production runtime files and service state. Use before risky maintenance or incident recovery.
disable-model-invocation: true
allowed-tools: Bash(ssh *), Bash(scp *), Bash(tar *), Read
---

# Backup Restore

## Purpose
Capture recoverable VM/runtime state and restore known-good snapshots when needed. Critical before phase transitions, major deploys, or incident recovery.

## Context
- References: [conventions](../_context/conventions.md), [known-issues](../_context/known-issues.md)
- Security: never access `.env` or `config/kalshi_key.pem`; credentials remain human-managed and must never be included in backup archives sent to local machine.
- Backup scope: code, config, position data, halt state. NOT credentials.
- Historical backups: `archive/vm_backup_feb12_profitable/`.

## Steps

### Backup Flow

1. **Determine backup scope** from `$ARGUMENTS`:
   - `full` — code + config + data + positions
   - `positions` — only `data/positions/`, `data/halt_state.json`
   - `config` — only `config/`

2. **Create backup archive on VM**:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'cd /opt/polymarket-bot && sudo tar czf /tmp/backup_$(date +%Y%m%d_%H%M%S).tar.gz \
       --exclude=".env" --exclude="config/kalshi_key.pem" --exclude=".venv" --exclude="node_modules" \
       data/positions/ data/halt_state.json config/ agents/ scripts/ dashboard/'
   ```

3. **Download backup to local machine**:
   ```bash
   scp -i ~/.ssh/sigma-soak-dublin-key.pem \
     "ubuntu@52.48.230.234:/tmp/backup_*.tar.gz" \
     /Users/rotemazriel/Trading/prediction-market-arbitrage-main/archive/
   ```

4. **Verify backup integrity**:
   ```bash
   tar tzf archive/backup_*.tar.gz | head -20
   # Confirm no .env or kalshi_key.pem in archive
   tar tzf archive/backup_*.tar.gz | grep -E "\.env|kalshi_key" && echo "SECURITY VIOLATION" || echo "Clean"
   ```

### Restore Flow

5. **Stop services before restore**:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo systemctl stop sigma-bot sigma-dashboard'
   ```

6. **Upload backup to VM**:
   ```bash
   scp -i ~/.ssh/sigma-soak-dublin-key.pem \
     archive/backup_YYYYMMDD_HHMMSS.tar.gz ubuntu@52.48.230.234:/tmp/
   ```

7. **Extract backup** (preserves existing .env and credentials):
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'cd /opt/polymarket-bot && sudo tar xzf /tmp/backup_YYYYMMDD_HHMMSS.tar.gz'
   ```

8. **Restart services and verify**:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo systemctl restart sigma-bot sigma-dashboard && sleep 5 && sudo systemctl status sigma-bot sigma-dashboard --no-pager'
   ```

9. **Verify restored state**:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo journalctl -u sigma-bot -n 30 --no-pager'
   ```

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | yes | - | `backup [full|positions|config]` or `restore <timestamp>`. |

## Expected Output
- Backup: verified archive with no credentials, stored in `archive/`.
- Restore: services running with restored state, logs confirm clean startup.

## Verification
1. Backup archive exists and passes integrity check.
2. No credentials in archive (security check).
3. After restore: both services active, health endpoints respond.
4. Position data consistent post-restore.

## Rollback
- If restore fails, re-apply the most recent known-good backup.
- If no backup available, use `git checkout` + fresh deploy via SCP/SSH to AWS Dublin.

## Related Skills
- [deploy-gcp](../deploy-gcp/SKILL.md)
- [check-bot-health](../check-bot-health/SKILL.md)
- [audit-positions](../audit-positions/SKILL.md)
