---
name: session-end
description: End-of-session routine to verify work, update documentation, create handoff notes, and leave the project in a clean state.
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Write, Bash(git *), Bash(pytest *), Bash(ruff *), Bash(wc *)
---

# Session End

## Purpose
Run a standardized end-of-session checklist to verify all changes, update relevant documentation, and create handoff notes for the next session.

## Context
- References: [conventions](../_context/conventions.md)
- Session handoff convention: branch name format `<topic>-<date>`.
- Git commit message convention: `[component] brief description`.

## Steps

### 1. Run Full Test Suite
```bash
pytest tests/ -x -q
```
Confirm: tests pass at baseline (1052+) with 0 failures.
If tests fail, fix before proceeding.

### 2. Run Linting
```bash
ruff check agents/ scripts/ config/ dashboard/backend/ --fix
black --check agents/ scripts/ config/ dashboard/backend/
```

### 3. Review All Changes
```bash
git diff --stat
git diff --name-only
```
Verify all changes are intentional and complete.

### 4. Update Documentation if Needed
Check if any of these need updates based on session work:
- `CLAUDE.md` — if project-level instructions changed
- `tasks/ROADMAP.md` — mark completed items, add new discoveries
- `.claude/skills/_context/known-issues.md` — add/remove issues
- Task file that initiated the session — update status

### 5. Capture Lessons Learned
If any new lessons were discovered during this session, append them to `tasks/lessons.md`:
- Add to the appropriate section (Trading & Execution, Infrastructure & Workflow, or Patterns to Avoid)
- Include the date and brief context for each new entry

### 6. Create Handoff Notes
If work is incomplete, create or update a task file:
```markdown
# Session Handoff: <date>

## Completed
- <what was done>

## In Progress
- <what's partially done, with state description>

## Next Steps
- <what the next session should pick up>

## Notes
- <any gotchas, discoveries, or context for next session>
```

### 7. Stage and Commit
```bash
git add -A
git commit -m "[component] brief description of session changes"
```
If multiple logical changes, use separate commits.

### 8. Report Session End Summary
```
SESSION END REPORT
==================
Tests: <X passed, Y failed>
Lint: <clean/issues>
Files changed: <count>
Commits: <count>
Handoff: <task file if incomplete work>
Status: CLEAN / NEEDS_ATTENTION
```

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | no | - | Optional: `--no-commit` to skip git commit, `--quick` for abbreviated check. |

## Expected Output
- All tests passing, lint clean.
- Changes committed with proper message.
- Handoff notes if work is incomplete.
- Clean session end report.

## Verification
1. `pytest tests/ -x -q` — 0 failures.
2. `ruff check` — 0 errors.
3. `git status` — clean working tree (or intentionally uncommitted).

## Rollback
Git commits can be reverted with `git revert HEAD`. Handoff notes are additive and can be deleted if incorrect.

## Related Skills
- [session-start](../session-start/SKILL.md)
- [run-tests](../run-tests/SKILL.md)
- [lint-typecheck](../lint-typecheck/SKILL.md)
