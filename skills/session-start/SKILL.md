---
name: session-start
description: Begin-of-session routine to establish context, check project state, and report current status before starting work.
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Bash(git *), Bash(pytest *), Bash(cat *), Bash(find *), Bash(wc *)
---

# Session Start

## Purpose
Run a standardized beginning-of-session checklist to understand current project state, recent changes, and any pending work before diving into tasks.

## Context
- References: [conventions](../_context/conventions.md), [known-issues](../_context/known-issues.md)
- This skill should be run at the start of every new coding session.
- Lessons learned: `tasks/lessons.md`

## Steps

### 1. Read Core Context
Read these files to establish project context:
- `CLAUDE.md` — project-level instructions
- `tasks/ROADMAP.md` — pending improvements
- Check for any open `tasks/*.md` files with incomplete items

### 2. Review Lessons Learned
Read `tasks/lessons.md` to refresh awareness of past mistakes and operational patterns.

### 3. Check Git Status
```bash
git status --short
git log --oneline -10
git branch --show-current
```
Report: current branch, uncommitted changes, recent commits.

### 4. Check Test Baseline
```bash
pytest tests/ -x -q --tb=no 2>&1 | tail -5
```
Expected baseline: **1052 passed, 0 failed, 7 skipped** (as of March 2026).
Flag any regression immediately.

### 5. Check for Recent Task Files
```bash
find tasks/ -name "*.md" -mtime -7 | sort
```
Read any recent tasks to understand ongoing work.

### 6. Check Pending Changes
```bash
# Uncommitted changes that may need attention
git diff --stat
git stash list
```

### 7. Report Session Start Summary
Present a concise summary:
```
SESSION START REPORT
====================
Branch: <current branch>
Uncommitted changes: <count>
Test baseline: <X passed, Y failed, Z skipped>
Recent tasks: <list>
Pending work: <from ROADMAP.md or task files>
Ready to work: YES/NO (flag any blockers)
```

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | no | - | Optional focus area for the session (e.g., "dashboard", "strategy"). |

## Expected Output
- Complete session start report with project state assessment.
- Any blockers or regressions flagged prominently.

## Verification
- Tests pass at baseline or better.
- No unresolved merge conflicts.
- Core context files successfully read.

## Rollback
Not applicable (read-only skill).

## Related Skills
- [session-end](../session-end/SKILL.md)
- [project-status](../project-status/SKILL.md)
- [run-tests](../run-tests/SKILL.md)
