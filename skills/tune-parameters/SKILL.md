---
name: tune-parameters
description: Adjust live trading parameters (buffers, cooldowns, risk thresholds, preset values) with controlled validation. Use when refining execution behavior.
disable-model-invocation: true
allowed-tools: Read, Grep, Bash(.venv/bin/python *), Bash(pytest *)
---

# Tune Parameters

## Purpose
Modify config presets safely, document rationale, and validate that changes don't break execution logic.

## Context
- References: [conventions](../_context/conventions.md), [known-issues](../_context/known-issues.md), [fee-structure](../_context/fee-structure.md)
- Security: do not touch credentials files.
- Config file: `config/live_test_config.py` contains `LiveTestConfig` dataclass and all named presets.
- Presets: `PHASE_1`, `PHASE_2`, `PHASE_3`, `PHASE_4`, `SOAK_TEST`, `PRODUCTION`, `SCALED_1`, `SCALED_2`.

## Steps

1. **Identify target preset and parameters** from `$ARGUMENTS`:
   ```bash
   cd /Users/rotemazriel/Trading/prediction-market-arbitrage-main
   grep -A 5 "^PHASE_1 = LiveTestConfig" config/live_test_config.py
   ```

2. **Understand current values** — read full preset definition:
   ```bash
   .venv/bin/python -c "
   from config.live_test_config import PHASE_1
   PHASE_1.log_active_config()
   "
   ```

3. **Validate proposed changes** — check constraints:
   - Fill buffer + pair_cost must not exceed `max_acceptable_pair_cost`
   - Kalshi buffer tiers must be sorted ascending by threshold
   - Poly buffer tiers must be sorted ascending by threshold
   - `max_total_exposure` must accommodate `max_open_positions × max_position_per_trade`
   - `stop_loss_balance` must be below initial balance

4. **Apply changes** to the target preset in `config/live_test_config.py`:
   - Add inline comment with date and rationale for each changed value
   - Preserve the existing comment style

5. **Run config validation**:
   ```bash
   .venv/bin/python -c "
   from config.live_test_config import PHASE_1
   PHASE_1.validate()
   PHASE_1.log_active_config()
   "
   ```

6. **Run execution strategy tests** (these test buffer/retry/unwind logic):
   ```bash
   .venv/bin/python -m pytest tests/test_execution_strategy.py -v
   ```

7. **Run full regression**:
   ```bash
   .venv/bin/python -m pytest tests/ -q
   ```

8. **Document changes** — update `tasks/ROADMAP.md` if parameters relate to roadmap items.

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | yes | - | Preset name and parameter key=value pairs to change. |

## Expected Output
- Updated config preset with documented rationale.
- Config validation passes.
- All tests pass.

## Verification
1. `PRESET.validate()` returns `True`.
2. `PRESET.log_active_config()` shows intended values.
3. Zero test regressions.

## Rollback
- Revert `config/live_test_config.py` changes via `git checkout -- config/live_test_config.py`.
- If already deployed, redeploy previous config: `./scripts/deploy/deploy_gcp.sh --update`.

## Related Skills
- [enable-phase](../enable-phase/SKILL.md)
- [deploy-gcp](../deploy-gcp/SKILL.md)
- [run-tests](../run-tests/SKILL.md)
