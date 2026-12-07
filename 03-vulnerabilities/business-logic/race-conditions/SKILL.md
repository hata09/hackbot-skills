---
name: race-conditions
description: Sub-skill of logic-flaws — TOCTOU race conditions on in-scope state-changing endpoints: double redeem/spend/vote via concurrent requests (Burp single-packet attack, Turbo Intruder, custom scripts). Invoke when logic-flaws targets a check-then-use flow (coupons, transfers, checkout, one-time tokens, inventory).
---

# race-conditions (sub-skill of `logic-flaws`)

**What**: endpoints that check a condition then use the resource without locking (TOCTOU) lose under concurrency. Fire N identical state-changing requests simultaneously; if more than one succeeds, the check was racy. Output: `outputs/vulns/<D>/race-leads.json`.

## Scope guard

In-scope hosts only, own accounts/test data only, small concurrency (10-50), off-peak, within rate limits. Never drain real balances/inventory — use the smallest value that proves the race.

## Run

1. Pick check-then-use endpoints: redeem coupon, transfer funds, vote, checkout, reserve inventory, consume one-time token, password-reset token.
2. Capture the request (Burp). Choose technique: Burp 2023.9+ **single-packet attack** (last-byte sync), Turbo Intruder `race-single-packet-attack` / `race.py`, or `seq 1 30 | xargs -P30 curl` for less precise races.
3. Send 10-50 concurrent identical requests; record each status code.
4. Verify state afterwards (balance, count, votes, token consumed once?) — multiple successes = confirmed.
5. Retry a few times (races are probabilistic); note success rate.
6. Log leads with observed effect; hand to `logic-flaws`.

Research: PortSwigger "Smashing the state machine" (single-packet timing gains); details: `logic-flaws/reference.md`.
