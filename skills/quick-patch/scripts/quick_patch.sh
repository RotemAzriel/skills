#!/usr/bin/env bash
set -euo pipefail

ROOT="/Users/rotemazriel/Trading/prediction-market-arbitrage-main"
SSH_KEY="$HOME/.ssh/sigma-soak-dublin-key.pem"
REMOTE_HOST="ubuntu@52.48.230.234"
REMOTE_DIR="/opt/polymarket-bot"

if [[ "$#" -lt 1 ]]; then
  echo "Usage: $0 <relative-path1> [relative-path2 ...]"
  exit 1
fi

cd "$ROOT"

for f in "$@"; do
  if [[ ! -e "$f" ]]; then
    echo "Missing file/path: $f"
    exit 1
  fi
  if [[ "$f" == ".env" || "$f" == "config/kalshi_key.pem" ]]; then
    echo "Refusing to package restricted file: $f"
    exit 1
  fi
done

STAMP="$(date +%Y%m%d_%H%M%S)"
ARCHIVE="/tmp/quick_patch_${STAMP}.tar.gz"

echo "[quick-patch] creating archive: $ARCHIVE"
tar czf "$ARCHIVE" "$@"

echo "[quick-patch] uploading archive"
scp -i "$SSH_KEY" "$ARCHIVE" "${REMOTE_HOST}:/tmp/"

echo "[quick-patch] extracting archive on VM"
ssh -i "$SSH_KEY" "$REMOTE_HOST" \
  "cd ${REMOTE_DIR} && sudo tar xzf /tmp/$(basename "$ARCHIVE")"

echo "[quick-patch] done"
echo "Consider restarting impacted services: sudo systemctl restart sigma-bot sigma-dashboard"
