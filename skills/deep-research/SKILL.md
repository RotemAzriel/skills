---
name: deep-research
description: Research a topic thoroughly by reading relevant code, docs, data, and web resources. Produces a structured research brief.
context: fork
allowed-tools: Read, Grep, Glob, Bash(find *), Bash(cat *), WebFetch, Agent
---

# Deep Research

## Purpose
Conduct thorough research on a specified topic by systematically gathering evidence from the codebase, documentation, data files, and optionally external sources. Produce a structured brief suitable for decision-making.

## Context
- References: all context files in `.claude/skills/_context/`
- Security: never access `.env` or `config/kalshi_key.pem`.
- Use subagents for parallel investigation when the topic spans multiple domains.

## Steps

### 1. Define Research Scope
Parse `$ARGUMENTS` to identify:
- Research question or topic
- Relevant domains (code, config, data, external APIs, docs)
- Desired depth (quick survey vs comprehensive analysis)

### 2. Gather Internal Evidence
Systematically search the codebase:
```bash
# Find relevant source files
grep -rl "<topic_keywords>" agents/ scripts/ config/ --include="*.py" | head -20

# Find relevant documentation
grep -rl "<topic_keywords>" docs/ .claude/ tasks/ --include="*.md" | head -20

# Find relevant data files
find data/ -name "*<topic>*" | head -10
```

### 3. Read and Analyze Key Files
For each relevant file found:
- Read the file (or key sections)
- Extract findings relevant to the research question
- Note connections between files/components

### 4. Check External References (if applicable)
For API or platform research:
- Read API documentation from `docs/api_reference/`
- Check `docs/api/POLYMARKET_API_INDEX.md` or `docs/api/FEES.md`
- Fetch external URLs if needed for current API docs

### 5. Synthesize Findings
Compile a structured research brief:

```markdown
# Research Brief: <topic>

## Question
<the specific question being researched>

## Summary
<2-3 sentence executive summary>

## Findings

### Finding 1: <title>
- **Source**: <file/doc reference>
- **Detail**: <what was found>
- **Relevance**: <how it relates to the question>

### Finding 2: ...

## Analysis
<interpretation of findings, connections, implications>

## Recommendations
<actionable next steps based on findings>

## Open Questions
<what remains unknown or needs further investigation>

## References
<list of all files and sources consulted>
```

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | yes | - | Research topic or question. Can include scope hints like `code-only`, `docs-only`. |

## Expected Output
- Structured research brief with evidence-backed findings and actionable recommendations.

## Verification
- All cited sources exist and contain the claimed information.
- Findings are factual, not speculative.
- Recommendations are actionable within the project context.

## Rollback
Not applicable (read-only skill).

## Related Skills
- [write-prompt](../write-prompt/SKILL.md)
- [project-status](../project-status/SKILL.md)
- [analyze-performance](../analyze-performance/SKILL.md)
