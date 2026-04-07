---
name: lint-typecheck
description: Run formatting, linting, and type checks to detect static issues before merge/deploy. Use for baseline code hygiene.
allowed-tools: Bash(ruff *), Bash(mypy *), Bash(black *), Read, Grep
---

# Lint Typecheck

## Purpose
Run the full static quality pipeline and report actionable diagnostics.

## Context
- References: [conventions](../_context/conventions.md)
- Security: never output secret values.
- Config: `pyproject.toml` defines all tool settings.
- Tools: `ruff` (lint + isort), `black` (format), `mypy` (type check).
- Line length: 100 (all tools), target: Python 3.11.

## Steps

1. **Run ruff linter** (fast, catches most issues):
   ```bash
   cd /Users/rotemazriel/Trading/prediction-market-arbitrage-main
   ruff check agents/ tests/ config/ dashboard/backend/
   ```

2. **Auto-fix safe issues** (if requested):
   ```bash
   ruff check agents/ tests/ --fix
   ```

3. **Check formatting** with black (dry-run):
   ```bash
   black agents/ tests/ config/ --check --diff
   ```

4. **Apply formatting** (if requested):
   ```bash
   black agents/ tests/ config/
   ```

5. **Run type checker**:
   ```bash
   mypy agents/ --ignore-missing-imports
   ```

6. **Scope to specific paths** if `$ARGUMENTS` is provided:
   ```bash
   ruff check $ARGUMENTS
   black $ARGUMENTS --check
   mypy $ARGUMENTS --ignore-missing-imports
   ```

7. **Summarize results**:
   - Ruff: count of errors by category (E=style, F=pyflakes, W=warnings, I=isort)
   - Black: list of files that would be reformatted
   - Mypy: count of errors by type

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | no | agents/ tests/ | Optional path scope for all tools. |

## Expected Output
- Per-tool pass/fail status.
- File-level issue list for any failures.
- Summary counts.

## Verification
1. All three tools complete without crashes.
2. Zero ruff errors on target paths.
3. Black reports no formatting changes needed.
4. Mypy errors are documented (some may be pre-existing due to `ignore_missing_imports`).

## Rollback
Not applicable (read-only static checks). Auto-fix changes can be reverted with `git checkout -- .`.

## Related Skills
- [run-tests](../run-tests/SKILL.md)
- [code-review](../code-review/SKILL.md)
