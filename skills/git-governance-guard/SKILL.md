---
name: git-governance-guard
description: Enforce Git hygiene and remote/local parity for this repo. Use when deciding commit/push/merge/rebase workflow, validating GitHub vs local sync, or preventing branch drift. Requires explicit human approval before final git actions like push, merge, rebase, reset, force-push, or branch deletion.
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Bash(git *), Bash(rg *), Bash(find *), Bash(gh *)
---

# Git Governance Guard

## Purpose
Keep local and GitHub state synchronized, prevent accidental branch drift, and require operator sign-off before final git decisions.

## Mandatory Rule
Do not execute final git actions without explicit human approval in the current session.

Final actions include:
- `git push` / `git push --force`
- `git merge`
- `git rebase`
- `git reset` (any mode)
- `git cherry-pick`
- branch deletion/rename operations
- tagging/release actions

For local commits, ask for approval before finalizing the commit message.

## Steps

### 1. Run Standard Checkpoint Command Block
Preferred:
```bash
scripts/bash/git_governance_checkpoint.sh
```

If the helper script is unavailable, run this exact sequence:
```bash
git status -sb
git branch --show-current
git remote -v
git rev-parse HEAD
git stash list --max-count=10
git worktree list
git fetch --all --prune
git rev-parse HEAD
git rev-parse origin/$(git branch --show-current)
git log --oneline --left-right --cherry-pick HEAD...origin/$(git branch --show-current)
git rev-parse origin/main
git log --oneline --left-right --cherry-pick HEAD...origin/main
```

### 2. Classify Working State (Strict Precedence)
Apply this order exactly:
1. `dirty_uncommitted`: tracked/untracked local changes
2. `diverged`: both sides have unique commits
3. `local_ahead`: local commits not pushed
4. `remote_ahead`: remote commits missing locally
5. `synced_clean`: clean and aligned

### 3. Use the Decision Matrix
Always present recommendation first, then at least one alternative plus tradeoff:

| Condition | Recommended Action | Alternative + Tradeoff | Requires Human Approval? |
|---|---|---|---|
| Local changes, no commit | Commit locally | Hold edits (lower immediate risk, slower checkpointing) | Yes (before commit message finalization) |
| Local ahead of origin | Push branch | Hold without push (safer, but no remote/CI visibility) | Yes |
| Diverged branch | Propose rebase or merge-from-origin strategy | Hold divergence (no conflict now, but drift worsens) | Yes |
| Ready for release | Merge/cherry-pick toward main path | Hold branch unmerged (safer, but delays release) | Yes |
| Not ready | Hold and report | Commit WIP checkpoint (better traceability, more commit churn) | No |

### 4. Ask Approval Before Final Action
Before any final action, ask one direct question and wait:
- "Approve pushing branch `<branch>` to origin now?"
- "Approve merging `<branch>` into `main` now?"
- "Approve rebasing `<branch>` onto `origin/main` now?"
- "Approve creating a local commit on `<branch>` with message: `<message>`?"

If approval is not explicit, stop at recommendations and do not execute.

### 5. Execute Approved Action
After approval, run only the approved commands. Avoid extra git operations.

### 6. Post-Action Verification
Always verify and report:
```bash
git status -sb
git rev-parse HEAD
git rev-parse origin/$(git branch --show-current)
git log --oneline -n 5 --decorate
```

## Output Contract
Return a concise "Git Governance Report" with:
1. Baseline state
2. Parity classification and evidence (SHAs + commit list summary)
3. Decision matrix used
4. Files updated
5. Actions taken (including approval checkpoints)
6. Remaining risks (stash/worktrees/divergence)
7. Recommended default policy for next sessions

## Related Skills
- [session-start](../session-start/SKILL.md)
- [session-end](../session-end/SKILL.md)
- [write-prompt](../write-prompt/SKILL.md)
