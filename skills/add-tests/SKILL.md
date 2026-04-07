---
name: add-tests
description: Add unit/integration tests for new functionality and regressions. Use whenever code behavior changes or bugs are fixed.
allowed-tools: Read, Grep, Bash(.venv/bin/python *), Bash(pytest *)
---

# Add Tests

## Purpose
Expand test coverage to lock in behavior and prevent recurrence of known failures.

## Context
- References: [conventions](../_context/conventions.md)
- Security: do not read credentials files.
- Test config: `pyproject.toml` → `[tool.pytest.ini_options]`, testpaths=`tests/`, addopts=`-v --tb=short`.
- Baseline: 1052 passed, 0 failed, 7 skipped (March 2026).
- Key pattern: mock external APIs (Polymarket/Kalshi), test gate logic with deterministic config.

## Steps

1. **Identify target** from `$ARGUMENTS` — file path, module, or bug ID to cover:
   ```bash
   cd /Users/rotemazriel/Trading/prediction-market-arbitrage-main
   # Find existing test files for the module
   grep -rl "from agents.services.live_trader" tests/ 2>/dev/null
   ```

2. **Study existing test patterns** — read a similar test file for conventions:
   ```bash
   # Execution tests are the best template for trading logic
   head -80 tests/test_execution_strategy.py
   ```

3. **Determine test type**:
   - **Unit test**: Isolated function, mock dependencies, test edge cases
   - **Integration test**: End-to-end flow with mocked APIs
   - **Regression test**: Reproduce a specific bug, then verify fix

4. **Write tests** following conventions:
   - File naming: `tests/test_{module_name}.py`
   - Class naming: `Test{Feature}`
   - Function naming: `test_{scenario}_{expected_outcome}`
   - Use `@pytest.fixture` for shared setup
   - Use `unittest.mock.patch` for external APIs
   - **IMPORTANT**: When using `MagicMock()` for config, explicitly set `use_parallel_execution=False` and other boolean flags (MagicMock attributes are truthy)

5. **Run new tests in isolation**:
   ```bash
   .venv/bin/python -m pytest tests/test_{new_file}.py -v
   ```

6. **Run full regression** to ensure no interference:
   ```bash
   .venv/bin/python -m pytest tests/ -q
   ```

7. **Verify coverage** of target behavior:
   - Each bug fix should have a test that would have caught the bug
   - Each new feature should have happy path + at least one error path
   - Gate/threshold tests should include boundary values

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | yes | - | Target: file path, module name, or bug description to cover. |

## Expected Output
- New test file or additions to existing test file.
- All new tests pass.
- Zero regressions in full suite.

## Verification
1. New tests pass individually.
2. Full regression shows no decrease in pass count.
3. New tests actually exercise the target code path (not vacuously passing).

## Rollback
- Remove or adjust tests that assert incorrect behavior assumptions.
- Never delete tests that catch real bugs without fixing the underlying issue.

## Related Skills
- [run-tests](../run-tests/SKILL.md)
- [code-review](../code-review/SKILL.md)
- [lint-typecheck](../lint-typecheck/SKILL.md)
