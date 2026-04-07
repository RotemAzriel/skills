---
name: code-review
description: Review code changes for correctness, risk, regressions, and missing tests before merge/deploy. Use for final change vetting.
context: fork
allowed-tools: Read, Grep, Bash(git *), Bash(.venv/bin/python *), Bash(pytest *)
---

# Code Review

## Purpose
Produce a risk-focused review with actionable findings, test gap analysis, and deploy readiness assessment.

## Context
- References: [conventions](../_context/conventions.md), [known-issues](../_context/known-issues.md)
- Security: never inspect secret files. Flag any diff that touches `.env` or credentials.
- Trading safety: any change to execution gates, buffer logic, or unwind paths requires extra scrutiny.

## Steps

1. **Determine review scope** from `$ARGUMENTS`:
   ```bash
   cd /Users/rotemazriel/Trading/prediction-market-arbitrage-main
   # Review uncommitted changes
   git diff --stat
   # Or review a specific range
   git log --oneline -10
   git diff HEAD~3..HEAD --stat
   ```

2. **Read the full diff**:
   ```bash
   git diff HEAD~1..HEAD   # or appropriate range
   ```

3. **Check for security violations**:
   - No secrets in diff (`grep -i "api_key\|secret\|password\|private_key"`)
   - No `.env` file modifications committed
   - No credential paths hardcoded

4. **Assess correctness**:
   - Verify logic changes match stated intent
   - Check edge cases: None values, empty collections, division by zero
   - Check type consistency (especially price types: float vs int cents)
   - Verify config changes are backward-compatible

5. **Assess trading risk** (for `agents/` changes):
   - Gate additions/removals — could this allow bad trades through?
   - Buffer/threshold changes — fee-adjusted profitability still positive?
   - Unwind path changes — are all one-sided fill cases handled?
   - Position tracking — state consistency across restarts?
   - Parallel execution — race conditions in ThreadPoolExecutor paths?

6. **Check test coverage**:
   ```bash
   # Are there tests for the changed files?
   for f in $(git diff --name-only HEAD~1..HEAD | grep '\.py$'); do
     base=$(basename "$f" .py)
     echo "$f → tests/test_${base}.py exists? $(test -f tests/test_${base}.py && echo YES || echo NO)"
   done
   ```

7. **Run tests**:
   ```bash
   .venv/bin/python -m pytest tests/ -q
   ```

8. **Run lint/type checks**:
   ```bash
   ruff check agents/ tests/
   mypy agents/ --ignore-missing-imports
   ```

9. **Produce findings** categorized by severity:
   - 🔴 **Critical**: Would cause data loss, financial loss, or security breach
   - 🟡 **Warning**: Potential edge case, missing test, or style issue
   - 🟢 **Suggestion**: Code improvement, readability, performance

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | no | HEAD | Commit range, branch name, or file scope to review. |

## Expected Output
- Ordered findings by severity with file:line references.
- Test gap analysis.
- Deploy readiness verdict: READY / NEEDS_CHANGES / BLOCKED.

## Verification
- Each finding maps to a specific line in the diff.
- Critical findings have reproduction steps or clear risk explanation.

## Rollback
Not applicable (read-only review workflow).

## Related Skills
- [run-tests](../run-tests/SKILL.md)
- [add-tests](../add-tests/SKILL.md)
- [lint-typecheck](../lint-typecheck/SKILL.md)
