---
name: run-tests
description: Run regression and targeted test suites for this repository before deploy or merge. Use whenever behavior-changing code is introduced.
allowed-tools: Bash(.venv/bin/python *), Bash(pytest *), Bash(ruff *), Bash(mypy *), Read, Grep
---

# Run Tests

## Purpose
Execute a deterministic test workflow that validates strategy logic, execution risk controls, and core service behavior before deployment.

## Context
- References: [conventions](../_context/conventions.md), [known-issues](../_context/known-issues.md)
- Security: do not print secrets.
- Use repository virtualenv for consistent dependency coverage.

## Steps
1. Move to repository root and verify virtualenv exists:
   ```bash
   cd /Users/rotemazriel/Trading/prediction-market-arbitrage-main
   test -x .venv/bin/python
   ```
2. Run targeted high-signal execution tests first:
   ```bash
   .venv/bin/python -m pytest tests/test_execution_strategy.py -v
   ```
3. Run full regression suite:
   ```bash
   .venv/bin/python -m pytest tests/ -q
   ```
4. Run lint and type checks when requested by change scope:
   ```bash
   ruff check agents/ tests/
   mypy agents/ --ignore-missing-imports
   ```
5. Record baseline known failures separately from new regressions.

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | no | full | `full`, `targeted`, or custom pytest path expression. |

## Expected Output
- Pass/fail summary for targeted and full suites.
- Clear list of new failures versus baseline known failures.
- Optional lint/typecheck output when requested.

## Verification
1. All requested commands complete and produce exit codes.
2. New failures (if any) are isolated with file/test names.
3. Baseline-only failures are explicitly marked as non-regressions.

## Rollback
Not applicable (read-only validation workflow).

## Related Skills
- [lint-typecheck](../lint-typecheck/SKILL.md)
- [add-tests](../add-tests/SKILL.md)
- [deploy-gcp](../deploy-gcp/SKILL.md)
