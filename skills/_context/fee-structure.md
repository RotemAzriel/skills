# Fee Structure

## Related Context
- Architecture: [architecture.md](./architecture.md)
- API Reference: [api-reference.md](./api-reference.md)
- Glossary: [glossary.md](./glossary.md)
- Config Presets: [config-presets.md](./config-presets.md)

## Polymarket Fee Formula
`fee = C * p * 0.25 * (p * (1 - p))^2`

- `C`: shares
- `p`: price per share (0 to 1)
- Fee is curve-based, not a flat bps schedule.
- BUY-side fee effect is share-denominated (not additional wallet debit).

## Kalshi Taker Fee Formula
`fee_cents = ceil(0.07 * C * P * (100 - P) / 10000)`

- `C`: contracts
- `P`: price in cents
- Fee uses integer arithmetic and rounds up.

## Practical Profit Model
- Gross payout per fully hedged pair is `quantity * 1.00`.
- Net depends on:
  - Polymarket leg cost and fee behavior.
  - Kalshi leg cost plus taker fee.
  - Any unwind cost from one-sided or retry-failure paths.

## Operational Guidance
- Validate expected profit after fees before execution.
- Treat unwind outcomes as separate realized-loss paths.
- Recheck pair-cost and fee-adjusted profitability after repricing.
