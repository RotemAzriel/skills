# API Reference

## Related Context
- Architecture: [architecture.md](./architecture.md)
- Fee Structure: [fee-structure.md](./fee-structure.md)
- Known Issues: [known-issues.md](./known-issues.md)
- Glossary: [glossary.md](./glossary.md)

## Platform APIs

### Polymarket
- REST base: `https://clob.polymarket.com`
- Market WS: `wss://ws-subscriptions-clob.polymarket.com/ws/market`
- User WS: `wss://ws-subscriptions-clob.polymarket.com/ws/user`
- Auth source: local `.env` (human-managed only)

### Kalshi
- REST base: `https://api.elections.kalshi.com`
- WS: `wss://api.elections.kalshi.com/trade-api/ws/v2`
- Auth: API key ID + RSA signing key path (human-managed only)

## AWS Runtime
- Region: `eu-west-1` (Dublin)
- Instance ID: `i-084c323371e9923e4`
- IP: `52.48.230.234`
- SSH Key: `~/.ssh/sigma-soak-dublin-key.pem`
- Primary remote command pattern:
  `ssh -i ~/.ssh/sigma-soak-dublin-key.pem ubuntu@52.48.230.234 '<cmd>'`

## Dashboard API (FastAPI)
- Health: `GET /api/v1/health`
- Detailed health: `GET /api/v1/health/detailed`
- Current metrics: `GET /api/v1/metrics/current`
- Authoritative positions: `GET /api/v1/positions/authoritative`
- Bot status: `GET /api/v1/bot/status`

## Common Remote Checks
- Bot status: `sudo systemctl status sigma-bot --no-pager`
- Dashboard status: `sudo systemctl status sigma-dashboard --no-pager`
- Bot logs: `sudo journalctl -u sigma-bot -f --no-pager`
- Dashboard logs: `sudo journalctl -u sigma-dashboard -n 80 --no-pager`

## Latency Notes
- Polymarket from NL region is typically lower latency than Kalshi.
- Pre-flight checks and execution timing are sensitive to network jitter.
- Use service logs and dashboard timing metrics to confirm behavior after changes.
