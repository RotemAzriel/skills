# Conventions

## Related Context
- Architecture: [architecture.md](./architecture.md)
- API Reference: [api-reference.md](./api-reference.md)
- Known Issues: [known-issues.md](./known-issues.md)
- Data Paths: [data-paths.md](./data-paths.md)
- Glossary: [glossary.md](./glossary.md)
- Config Presets: [config-presets.md](./config-presets.md)

## Security Rules (Mandatory)
- Never read or print `/Users/rotemazriel/Trading/prediction-market-arbitrage-main/.env`.
- Never read or print `/Users/rotemazriel/Trading/prediction-market-arbitrage-main/config/kalshi_key.pem`.
- Never run live trading commands without explicit user confirmation.

## Operational Defaults
- Use systemd services on AWS Dublin: `sigma-bot`, `sigma-dashboard`.
- Use `screen` only as legacy fallback.
- Remote commands via: `ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 '<cmd>'`

## Development Workflow
1. Keep changes scoped and reversible.
2. Run tests before deploy.
3. Keep deploy steps deterministic and logged.
4. Avoid mixing runtime infrastructure edits with strategy edits in one patch.

## Validation Expectations
- Primary regression command: `.venv/bin/python -m pytest tests/ -q`
- Test baseline: **1147 passed, 0 failed, 7 skipped** (April 2026). Flag any regression.
- Optional fast checks for iteration:
  - `.venv/bin/python -m pytest tests/test_execution_strategy.py -v`
  - `ruff check agents/ tests/`
  - `mypy agents/ --ignore-missing-imports`

## Pre-Deploy Checklist
1. Confirm git status and intended diff.
2. Run required tests.
3. Verify no credentials are touched.
4. Deploy to AWS Dublin via SCP/SSH (see `deploy-aws` skill).
5. Verify service health and logs immediately after restart.

## Post-Deploy Checks
1. `sudo systemctl status sigma-bot --no-pager`
2. `sudo systemctl status sigma-dashboard --no-pager`
3. `sudo journalctl -u sigma-bot -n 80 --no-pager`
4. Confirm dashboard health endpoint responds.

## Do / Do Not
- Do keep commands explicit and copy-pasteable.
- Do include rollback instructions for state-changing tasks.
- Do not edit credentials files.
- Do not apply broad destructive git operations.
