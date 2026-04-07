---
name: add-asset
description: Add a new tradable asset end-to-end across scanner, config, and tests. Use when extending supported instruments.
disable-model-invocation: true
allowed-tools: Read, Grep, Bash(.venv/bin/python *), Bash(pytest *)
---

# Add Asset

## Purpose
Introduce a new asset path consistently across market discovery, execution, and validation layers.

## Context
- References: [architecture](../_context/architecture.md), [conventions](../_context/conventions.md)
- Security: never inspect secrets files.
- Key files: `agents/market_maker/market_matcher.py` (asset registration), `config/live_test_config.py` (presets), `agents/market_maker/cross_platform_scanner.py` (discovery).

## Steps

1. **Verify asset exists on both platforms**:
   - Check Polymarket Gamma API for `{asset}-updown-15m-*` slug pattern
   - Check Kalshi for `KX{ASSET}15M-*` ticker pattern
   ```bash
   cd /Users/rotemazriel/Trading/prediction-market-arbitrage-main
   .venv/bin/python -c "
   from agents.market_maker.market_matcher import CryptoAsset
   print([a.value for a in CryptoAsset])
   "
   ```

2. **Add asset to `CryptoAsset` enum** in `agents/market_maker/market_matcher.py`:
   - Add new member (e.g., `DOGE = 'doge'`)
   - Verify slug parsing handles new asset name in `PolymarketMarket.from_slug()`
   - Verify Kalshi ticker generation works in `KalshiMarket.generate_kalshi_ticker()`

3. **Validate market matching** — confirm the new asset creates valid `MarketPair` objects:
   ```bash
   .venv/bin/python -c "
   from agents.market_maker.market_matcher import MarketMatcher, CryptoAsset
   mm = MarketMatcher()
   # Test slug parsing and ticker generation for the new asset
   tickers = mm.get_expected_markets([CryptoAsset.NEW_ASSET])
   print(tickers)
   "
   ```

4. **Add asset to scanner `--assets` CLI** in `scripts/deploy/run_cross_platform.py`:
   - Add to `ASSET_MAP` dict and `--assets all` list

5. **Tune parameters** — create initial buffer tiers if the new asset has different liquidity characteristics:
   - Review `config/live_test_config.py` PHASE_1 preset
   - Consider starting with conservative (tighter) buffers

6. **Add tests** for the new asset:
   - Add to `test_multi_asset.py` asset list
   - Add slug parsing test in `test_market_matcher.py` (if exists) or core test file
   - Add Kalshi ticker generation test

7. **Run regression**:
   ```bash
   .venv/bin/python -m pytest tests/ -q
   ```

8. **Paper trade test** — run scanner locally for 1 window cycle:
   ```bash
   python scripts/deploy/run_cross_platform.py --assets {new_asset} --hours 0.5
   ```

## Inputs
| Parameter | Required | Default | Description |
|---|---|---|---|
| `$ARGUMENTS` | yes | - | Asset identifier (e.g., `xrp`, `doge`) and rollout scope. |

## Expected Output
- New asset appears in `CryptoAsset` enum and scanner discovery.
- Market pairs are created successfully for the asset.
- Paper trading produces valid price evaluations.

## Verification
1. `CryptoAsset` enum includes the new asset.
2. `get_expected_markets()` returns slug/ticker pairs for the asset.
3. All tests pass (zero regressions).
4. Paper trading logs show successful market discovery and price evaluation.

## Rollback
- Revert asset-specific changes in `market_matcher.py`, `run_cross_platform.py`, and config.
- Remove new tests only if they depend on removed code.

## Related Skills
- [run-tests](../run-tests/SKILL.md)
- [tune-parameters](../tune-parameters/SKILL.md)
- [deploy-gcp](../deploy-gcp/SKILL.md)
