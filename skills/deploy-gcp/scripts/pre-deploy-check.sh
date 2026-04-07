#!/usr/bin/env bash
set -euo pipefail

ROOT="/Users/rotemazriel/Trading/prediction-market-arbitrage-main"
cd "$ROOT"

echo "[pre-deploy] repository: $ROOT"

echo "[pre-deploy] checking virtualenv"
test -x .venv/bin/python

echo "[pre-deploy] running targeted execution tests"
.venv/bin/python -m pytest tests/test_execution_strategy.py -q

echo "[pre-deploy] running full test suite"
.venv/bin/python -m pytest tests/ -q

echo "[pre-deploy] complete"
