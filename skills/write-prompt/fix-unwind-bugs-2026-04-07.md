# Task: Fix Two Unwind Safety Bugs in live_trader.py (April 7, 2026)

## Objective
Fix two root-cause bugs that caused real money losses on April 6 (LIVE-000002) — an empty
Kalshi book that bypassed the pre-execution gate, and a B2 propagation guard with an
insufficient wait. Both bugs must be fixed, tested, and verified before the next live run.

## Incident Summary
On April 6 at 20:46 UTC, LIVE-000002 resulted in a real $2.46 loss:
1. Kalshi IOC was submitted against an empty REST book → canceled
2. Poly FOK filled successfully (5.5 YES shares @ $0.44)
3. Poly unwind found 0 on-chain balance after only 0.75s → declared done
4. Poly YES expired worthless at settlement → $2.46 real loss

Both bugs must be fixed before firing another IOC/FOK pair.

## Context Files
Read these before making any changes:

| File | Why |
|------|-----|
| `agents/services/live_trader.py` lines 589–618 | `_get_kalshi_orderbook()` — WS-cache-first logic |
| `agents/services/live_trader.py` lines 1885–1960 | Parallel pre-flight block |
| `agents/services/live_trader.py` lines 2134–2195 | Book walk gate — Bug A site |
| `agents/services/live_trader.py` lines 7225–7270 | B2 guard in `_unwind_polymarket_position()` — Bug B site |
| `config/live_test_config.py` lines (poly_ambiguous_*)  | Retry pattern to mirror in B2 fix |
| `tests/test_execution_strategy.py` | Add new regression tests here |

## Reference
- Architecture: `.claude/skills/_context/architecture.md`
- Trading safety: `.claude/rules/trading-safety.md`
- Testing rules: `.claude/rules/testing.md`
- Test baseline: **1150 passed, 7 skipped, 0 failed**

## Bug A — Empty Kalshi Book Bypasses Pre-Execution Gate

### Root Cause
`_get_kalshi_orderbook()` (line 589) uses WS cache if age < 5s, else falls back to REST.
When REST returns an empty book, `get_market_orderbook()` returns `{}` (falsy empty dict).
Back in `execute_opportunity()`, line 2134:

```python
if kalshi_orderbook:          # {} is falsy → False → book walk SKIPPED
    executable_levels = self._kalshi_buy_levels_from_orderbook(...)
    if not executable_levels:
        return ArbitrageExecutionResult(success=False, ...)
```

When `kalshi_orderbook` is falsy (`None` or `{}`), the entire book walk block is skipped
and execution proceeds — submitting both IOC and FOK into a confirmed-empty Kalshi book.

### Evidence from live_run.log
```
20:46:36 | WARNING | Kalshi orderbook empty for KXBTC15M-26APR061700-00 (API returned zero levels)
20:46:36 | INFO    | ⚡ Pre-flight checks completed in 0.099s (parallel)
20:46:36 | INFO    | ⚡ PARALLEL EXECUTION: Kalshi IOC @ 49c + Poly FOK @ $0.440
```
Pre-flight returned empty book but parallel execution fired anyway.

### Fix
At line 2133 (just before `if kalshi_orderbook:`), add a hard block:

```python
# Hard block: if Kalshi book is unavailable or empty, do not submit either leg.
# An empty book means the market maker has pulled quotes — IOC will cancel
# and Poly will be left unhedged.
if not kalshi_orderbook:
    logger.warning(
        f"Kalshi orderbook unavailable or empty for {kalshi_ticker} — aborting pre-IOC"
    )
    self.failed_trades += 1
    self.total_trades += 1
    return ArbitrageExecutionResult(
        success=False,
        error="Kalshi orderbook unavailable or empty — aborting pre-IOC",
    )
```

The existing `if kalshi_orderbook:` block at line 2134 then only runs when the book has
actual data, and the `if not executable_levels:` check inside it handles the case where
the book exists but the specific side we need is empty.

---

## Bug B — B2 Guard Waits Only 0.75s for ~17s On-Chain Propagation

### Root Cause
In `_unwind_polymarket_position()` (line 7233), the B2 guard performs exactly ONE retry
with a 0.75s sleep:

```python
# B2 guard: ...one retry with a 0.75 s sleep before trusting a zero-balance early exit.
_zero_balance_retried = False
...
if not _zero_balance_retried and total_filled == 0:
    _zero_balance_retried = True
    logger.info("...waiting 0.75s for on-chain propagation (B2 guard)")
    time.sleep(0.75)
    continue  # re-check balance at the same price level
```

The April 5 incident showed Polygon on-chain propagation takes ~17s. One 0.75s retry is
insufficient — the second check still finds 0 balance, declares the unwind done, and the
Poly position is abandoned unhedged.

### Fix
Replace the single-retry 0.75s guard with a retry loop using the existing config values
`poly_ambiguous_retry_count` and `poly_ambiguous_safety_delay_seconds` (or sensible
defaults if config attributes are missing):

```python
# B2 guard: Polygon on-chain propagation typically takes 5-20s after a FOK fill.
# Retry up to N times with increasing waits before trusting a zero balance.
_b2_retries = 0
_b2_max_retries = getattr(self._config, "poly_ambiguous_retry_count", 3)
_b2_interval = getattr(self._config, "poly_ambiguous_safety_delay_seconds", 5.0)
```

Then replace the inner `if not _zero_balance_retried and total_filled == 0:` block with:

```python
if _b2_retries < _b2_max_retries and total_filled == 0:
    _b2_retries += 1
    logger.info(
        f"   Balance {current_balance:.6f} ≤ dust (B2 guard retry "
        f"{_b2_retries}/{_b2_max_retries}) — waiting {_b2_interval:.1f}s "
        f"for on-chain propagation"
    )
    time.sleep(_b2_interval)
    continue  # re-check balance at the same price level
```

With default config (retry_count=3, delay=5.0s), this gives up to 15s of retries — enough
to cover typical Polygon propagation. Do not remove the old `_zero_balance_retried`
variable name without searching for any other references to it.

---

## Implementation Plan

**Enter plan mode** and work through the following steps. Mark each complete before moving on.

### Step 1 — Verify bug locations against current code
Before editing, read the exact lines cited above and confirm the code matches the root
cause description. If anything differs, diagnose and update the fix accordingly.

### Step 2 — Fix Bug A (empty book hard block)
- Add the hard block at line ~2133 in `live_trader.py`
- Confirm the existing `if kalshi_orderbook:` block at line 2134 is unchanged
- Confirm `if not executable_levels:` guard inside (line 2141) remains intact

### Step 3 — Fix Bug B (B2 guard retry loop)
- Replace the single `_zero_balance_retried` guard (lines 7233–7262) with the retry loop
- Use `getattr(self._config, "poly_ambiguous_retry_count", 3)` for safe config access
- Use `getattr(self._config, "poly_ambiguous_safety_delay_seconds", 5.0)` for delay

### Step 4 — Write regression tests
Add to `tests/test_execution_strategy.py`:

**Test A1: Empty REST book blocks execution**
- Configure `_get_kalshi_orderbook` to return `{}` (empty dict)
- Call `execute_opportunity(...)`
- Assert result `success=False`
- Assert `error` contains "unavailable or empty"
- Assert Poly `place_limit_order` was NEVER called

**Test A2: None book blocks execution**
- Same as A1 but `_get_kalshi_orderbook` returns `None`

**Test B1: B2 guard retries until balance appears**
- Mock `get_token_balance` to return 0 three times, then 5.5 on 4th call
- Mock `time.sleep`
- Call `_unwind_polymarket_position(...)`
- Assert `time.sleep` called 3 times (3 retries before balance found)
- Assert final result shows filled quantity > 0

**Test B2: B2 guard gives up after max retries**
- Mock `get_token_balance` to always return 0
- Assert `_unwind_polymarket_position` returns with `filled=0` (no infinite loop)
- Assert `time.sleep` called exactly `poly_ambiguous_retry_count` times

### Step 5 — Run full test suite
```bash
# Targeted first
.venv/bin/python -m pytest tests/test_execution_strategy.py -v --tb=short

# Full regression — must pass at 1154 (1150 baseline + 4 new)
.venv/bin/python -m pytest tests/ -q --tb=short
```

### Step 6 — Deploy to AWS Dublin
```bash
# Package changed files
tar czf /tmp/fix_unwind_bugs.tar.gz \
  agents/services/live_trader.py \
  tests/test_execution_strategy.py

# Deploy
scp -i ~/.ssh/sigma-soak-dublin-key.pem \
  /tmp/fix_unwind_bugs.tar.gz \
  ubuntu@52.48.230.234:/tmp/

ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
  "cd /opt/polymarket-bot && tar xzf /tmp/fix_unwind_bugs.tar.gz"
```

### Step 7 — Reset circuit breaker on AWS
```bash
ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
  "echo '{\"cumulative_loss\": 0.0, \"triggered\": false, \"updated_at\": \"2026-04-07T00:00:00+00:00\"}' \
  > /opt/polymarket-bot/data/positions/circuit_breaker.json"
```

### Step 8 — Paper soak verification (1 hour minimum)
Run the dry-run soak to confirm both fixes work before going live:
```bash
ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 \
  "cd /opt/polymarket-bot && screen -dmS soak bash -c \
  '.venv/bin/python3 scripts/soak_test_dry_run.py \
  --hours 2 --assets btc --config-preset PAPER_PHASE_1 \
  2>&1 | tee soak_verify.log'"
```

Watch for:
- No `Kalshi orderbook empty` warnings followed by `PARALLEL EXECUTION` (Bug A fixed)
- Any `B2 guard retry` log lines showing the retry loop working
- Paper trade fires cleanly without phantom loss

---

## Success Criteria

| Check | Pass condition |
|-------|---------------|
| Test A1/A2 | Empty/None book returns `success=False` before Poly fires |
| Test B1 | Unwind retries until balance found, correct fill recorded |
| Test B2 | Unwind gives up cleanly after max retries, no hang |
| Full suite | 1154 passed, 0 failed |
| Paper soak | ≥1 paper trade fires cleanly; no phantom CB trip |
| CB state | `triggered=false, cumulative_loss=0.0` on AWS before live run |

**Do not approve another live run until all 6 checks pass.**

## Rules
- Run tests after every code change
- Never edit `.env` or `config/kalshi_key.pem`
- Use `getattr(self._config, "attr", default)` for all new config access (MagicMock trap)
- Commit with message: `fix: empty Kalshi book gate + B2 unwind retry loop`
- Do not modify any config presets
