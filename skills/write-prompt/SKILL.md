---
name: write-prompt
description: Generate a well-structured task prompt or spec referencing all relevant project files. Uses structured prompt anatomy for clear delegation.
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Bash(find *)
---

# Write Prompt

## Purpose
Create a comprehensive, well-structured task prompt that can be handed to another agent or used as a task specification. Auto-discovers relevant files based on the task domain.

## Context
- References: [conventions](../_context/conventions.md), [architecture](../_context/architecture.md)
- Prompt structure follows: Task → Context Files → Reference → Brief → Rules → Conversation → Plan → Alignment.
- All file references should use absolute paths from project root.

## Steps

### 1. Understand the Task Domain
Parse `$ARGUMENTS` to identify:
- What area of the codebase is involved (agents, dashboard, config, scripts, etc.)
- What type of work (feature, bugfix, investigation, deploy, optimization)
- What the expected outcome is

### 2. Auto-Discover Relevant Files
Based on the domain, gather file lists:
```bash
# For agent/trading work:
find agents/ -name "*.py" | head -30
# For dashboard work:
find dashboard/ -name "*.py" -o -name "*.tsx" | head -30
# For config work:
find config/ -name "*.py"
# For deploy work:
find scripts/deploy/ -type f
```

### 3. Read Key Files for Context
Read the most relevant 3-5 files to understand current state:
- Entry points and main logic files
- Config files that govern behavior
- Test files that define expected behavior

### 4. Compose the Prompt
Structure the output as:

```markdown
# Task: <concise title>

## Objective
<1-2 sentences describing what needs to be done>

## Context Files
<list of files to read, with brief description of each>

## Reference
- Architecture: docs/ARCHITECTURE.md
- Conventions: .claude/skills/_context/conventions.md
- <domain-specific references>

## Brief
<detailed description of the task, current state, and desired outcome>

## Rules
- Run tests after changes: pytest tests/ -x -q
- Follow code style: ruff check, black format, mypy type check
- Never modify .env or kalshi_key.pem
- <domain-specific rules>

## Plan
1. <step 1>
2. <step 2>
...

## Alignment
- Success criteria: <what "done" looks like>
- Verification: <how to confirm it works>
```

### 5. Validate the Prompt
- Confirm all referenced files exist
- Ensure no security-sensitive files are referenced for reading
- Check that the plan is actionable and complete

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | yes | - | Description of the task to create a prompt for. |

## Expected Output
A complete, copy-pasteable prompt/spec in markdown format that another agent can execute independently.

## Verification
- All referenced files exist in the workspace.
- Prompt follows the structured anatomy.
- No security-sensitive file references.

## Rollback
Not applicable (read-only skill).

## Related Skills
- [session-start](../session-start/SKILL.md)
- [deep-research](../deep-research/SKILL.md)
- [project-status](../project-status/SKILL.md)
