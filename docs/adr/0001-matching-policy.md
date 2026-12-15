## ADR-0001: Matching Policy

- **Status:** Accepted
- **Date:** 2026-11-13

### Context

Cashdaq needs a matching policy to establish how buy and sell orders are combined in the order book.
This process must award the most competitive prices and respect the arrival order at the same level prices.

### Decision

The matching engine uses Price-Time priority:

- Orders with better prices are matched first. Higher bids have higher priority over lower ones. And lower asks have
higher priority over higher ones.