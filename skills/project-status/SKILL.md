---
name: project-status
description: Compile a comprehensive current project status report including test results, git state, open tasks, and trading metrics.
context: fork
allowed-tools: Read, Grep, Glob, Bash(git *), Bash(pytest *), Bash(find *), Bash(wc *), Bash(cat *)
---

# Project Status

## Purpose
Generate a snapshot of the entire project's current state: code health, test results, open work items, recent changes, and trading status (if available).

## Context
- References: [conventions](../_context/conventions.md), [known-issues](../_context/known-issues.md)
- Test baseline: 1052 passed, 0 failed, 7 skipped (March 2026).

## Steps

### 1. Git Status
```bash
git branch --show-current
git log --oneline -5
git status --short | wc -l
git stash list
```

### 2. Test Results
```bash
pytest tests/ -x -q --tb=no 2>&1 | tail -5
```
Compare against baseline. Flag regressions.

### 3. Code Quality
```bash
ruff check agents/ scripts/ config/ --statistics 2>&1 | tail -10
```

### 4. Open Tasks
```bash
# Recent/active task files
find tasks/ -name "*.md" -mtime -30 | sort

# TODO items in skills
grep -rl "TODO" .claude/skills/ --include="*.md" | head -10

# Known issues
cat .claude/skills/_context/known-issues.md | head -30
```

### 5. Codebase Metrics
```bash
# Line counts by area
find agents/ -name "*.py" | xargs wc -l | tail -1
find tests/ -name "*.py" | xargs wc -l | tail -1
find dashboard/ -name "*.py" -o -name "*.tsx" -o -name "*.ts" | xargs wc -l | tail -1

# File counts
find agents/ -name "*.py" | wc -l
find tests/ -name "*.py" | wc -l
```

### 6. Trading Data Status (if available)
```bash
# Recent position data
find data/positions/ -name "*.json" -mtime -7 | wc -l
find data/live_trades/ -name "*.json" -mtime -7 | wc -l

# Halt state
cat data/halt_state.json 2>/dev/null || echo "No halt state"
```

### 7. Compile Status Report
```
PROJECT STATUS REPORT
======================
Date: <current date>
Branch: <branch>
Recent Commits: <last 5 one-liners>

CODE HEALTH
  Tests: <X passed, Y failed, Z skipped> (baseline: 1052/0/7)
  Lint Issues: <count>
  Uncommitted Changes: <count>

CODEBASE METRICS
  Agent Code: <lines> lines across <N> files
  Tests: <lines> lines across <N> files
  Dashboard: <lines> lines across <N> files

OPEN WORK
  Active Tasks: <list>
  TODO Items in Skills: <count>
  Known Issues: <count>

TRADING STATUS
  Recent Positions: <N> (last 7 days)
  Recent Trades: <N> (last 7 days)
  Halt State: <active/clear>

SUMMARY: <one-line project health assessment>
```

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | no | full report | Optional: `--quick` for abbreviated version, `--code-only` to skip trading data. |

## Expected Output
- Complete project status report with all sections populated.

## Verification
- Test counts are accurate (run, not cached).
- Git status reflects actual working tree.
- All file counts verified.

## Rollback
Not applicable (read-only skill).

## Related Skills
- [session-start](../session-start/SKILL.md)
- [run-tests](../run-tests/SKILL.md)
- [analyze-performance](../analyze-performance/SKILL.md)
