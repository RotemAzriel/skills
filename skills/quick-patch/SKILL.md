---
name: quick-patch
description: Apply a targeted hotfix by packaging selected files and transferring them to the AWS Dublin VM. Use when a full redeploy is unnecessary.
disable-model-invocation: true
allowed-tools: Bash(tar *), Bash(scp *), Bash(ssh *), Read, Grep
---

# Quick Patch

## Purpose
Push a minimal file-level patch to `/opt/polymarket-bot` for urgent fixes without running a full deployment workflow.

## Context
- References: [conventions](../_context/conventions.md), [api-reference](../_context/api-reference.md), [known-issues](../_context/known-issues.md)
- Security: never include `.env` or `config/kalshi_key.pem` in patch archives.
- Use this only for small, isolated fixes.

## Steps
1. Prepare exact changed file list from repository root.
2. Run helper script with explicit paths:
   ```bash
   cd /Users/rotemazriel/Trading/prediction-market-arbitrage-main
   ./.claude/skills/quick-patch/scripts/quick_patch.sh <path1> <path2> <pathN>
   ```
3. If runtime code was patched, restart impacted service(s):
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo systemctl restart sigma-bot sigma-dashboard'
   ```
4. Validate service and logs after restart:
   ```bash
   ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
     'sudo systemctl status sigma-bot sigma-dashboard --no-pager; sudo journalctl -u sigma-bot -n 60 --no-pager'
   ```

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | yes | - | Space-separated relative file paths to patch. |

## Expected Output
- Archive is created from only requested files.
- Archive is copied and extracted under `/opt/polymarket-bot`.
- Services restart cleanly when required.

## Verification
1. Patch script exits successfully.
2. Remote extraction command completes with no tar errors.
3. Post-restart logs reflect updated code path behavior.

## Rollback
1. Run full controlled deploy from previous good commit:
   ```bash
   cd /Users/rotemazriel/Trading/prediction-market-arbitrage-main
   git checkout <previous-good-commit>
   # Deploy via SCP/SSH to AWS Dublin:
   bash scripts/deploy/connect_aws.sh shell  # then manually update files
   ```
2. If patch introduced runtime instability, prefer full redeploy rollback over repeated hotfixes.

## Related Skills
- [deploy-gcp](../deploy-gcp/SKILL.md)
- [tail-logs](../tail-logs/SKILL.md)
- [check-bot-health](../check-bot-health/SKILL.md)
