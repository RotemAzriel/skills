---
name: sample-skill
description: Describe what this skill does and when to use it.
---

# Sample Skill

## Purpose
Define the exact objective of this skill in one short paragraph.

## Context
- Security: never access `.env` or `config/kalshi_key.pem`.
- Link required references in `../_context/`.
- State side effects and risk profile.

## Steps
1. List deterministic steps in execution order.
2. Include full commands and expected checkpoints.
3. Add explicit stop conditions and escalation points.

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | no | - | Optional runtime arguments. |

## Expected Output
- Define concrete success conditions.
- Define artifacts, logs, or status checks to produce.

## Verification
1. List exact verification commands.
2. Include expected result patterns.

## Rollback
1. Provide rollback instructions for state-changing skills.
2. For read-only skills, write `Not applicable (read-only skill)`.

## Related Skills
- Link adjacent skills by relative path.
