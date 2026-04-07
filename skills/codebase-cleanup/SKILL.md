---
name: codebase-cleanup
description: Iterate through the codebase to identify stale/unused files, suggest removals (with human approval), add README.md where missing, and check file organization.
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Bash(find *), Bash(wc *), Bash(git *)
---

# Codebase Cleanup

## Purpose
Maintain codebase hygiene by identifying dead code, missing documentation, organizational issues, and stale artifacts. All removals require explicit human approval.

## Context
- References: [conventions](../_context/conventions.md), [architecture](../_context/architecture.md)
- Security: never access `.env` or `config/kalshi_key.pem`.
- Project root: `/Users/rotemazriel/Trading/prediction-market-arbitrage-main`.
- Archive directory: `archive/` for retired files.

## Steps

### 1. Identify Missing README.md Files
```bash
# Find directories without README.md
for dir in agents agents/connectors agents/services agents/strategies agents/utils agents/storage agents/polymarket agents/sports agents/market_maker agents/application scripts config data tests; do
  [ ! -f "$dir/README.md" ] && echo "Missing: $dir/README.md"
done
```

### 2. Find Potentially Stale Files
```bash
# Files not modified in 90+ days
find agents/ scripts/ -name "*.py" -mtime +90 | head -30

# Empty or near-empty Python files
find agents/ -name "*.py" -size -100c

# Duplicate CSV files at root vs data/
ls -la *.csv data/*.csv 2>/dev/null
```

### 3. Check for Unused Imports/Code
```bash
# Find Python files with no imports from within the project
# (potential standalone/dead files)
for f in $(find agents/ -name "*.py"); do
  refs=$(grep -rl "$(basename $f .py)" agents/ --include="*.py" | grep -v "$f" | wc -l)
  [ "$refs" -eq 0 ] && echo "Unreferenced: $f"
done
```

### 4. Verify Test Coverage Alignment
```bash
# Find source files without corresponding test files
for f in $(find agents/ -name "*.py" -not -name "__init__.py"); do
  base=$(basename $f .py)
  test_exists=$(find tests/ -name "test_${base}.py" | wc -l)
  [ "$test_exists" -eq 0 ] && echo "No test: $f"
done
```

### 5. Present Findings for Approval
**CRITICAL**: Never delete or move files without presenting findings and getting explicit human approval.

Report format:
```
CODEBASE CLEANUP REPORT
========================
Missing READMEs: <list>
Stale files (90+ days): <list>
Unreferenced modules: <list>
Duplicate files: <list>
Untested modules: <list>

RECOMMENDED ACTIONS (awaiting approval):
1. Create README.md for: <dirs>
2. Archive to archive/: <files>
3. Remove duplicates: <files>
```

### 6. Execute Approved Actions
After human approval, perform only the approved actions:
- Create missing README.md files with module description
- Move stale files to `archive/` (never delete)
- Remove verified duplicates

### 7. Verify Post-Cleanup
```bash
pytest tests/ -x -q  # Ensure nothing broke
ruff check agents/ --select I  # Import ordering
```

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | no | full scan | Optional: `scope=<directory>` to limit scan, or `dry-run` for report only. |

## Expected Output
- Cleanup report with categorized findings.
- After approval: executed actions with verification.

## Verification
1. All tests pass after changes.
2. No broken imports.
3. Missing README.md files created.

## Rollback
- Files moved to `archive/` can be restored with `mv archive/<file> <original_path>`.
- Use `git checkout -- <path>` for any unintended modifications.

## Related Skills
- [run-tests](../run-tests/SKILL.md)
- [lint-typecheck](../lint-typecheck/SKILL.md)
- [code-review](../code-review/SKILL.md)
