---
name: logic-flaws
description: Hunt business-logic flaws on in-scope apps — price/quantity/currency tampering (negative, fractional, type confusion), coupon/referral reuse, workflow step skipping, and race conditions (TOCTOU double-spend) on state-changing endpoints. Use when the task mentions "business logic", "logic flaw", "race condition", "TOCTOU", "price tampering", "coupon reuse", "double spend".
---

# logic-flaws

Logic bugs are what the app *assumes* about its users — and attackers break assumptions. Scanners can't find them; you need the intended workflow, then ask "what if I do X instead?". Two families dominate bug bounty: (1) tampering with trusted values — prices, quantities, currencies, boolean flags, IDs sent from the client and never re-validated server-side (negative/fractional/zero values, type confusion, mass assignment, parameter pollution); (2) race conditions — state-changing endpoints (redeem, transfer, vote, checkout, one-time tokens) that check-then-use without locking, beaten by sending 10-50 concurrent requests (Burp single-packet attack / Turbo Intruder). Workflow abuse (skipping steps, replaying steps, out-of-order calls) is the third. Always test on your own account/data and keep impact financial-proof, not destructive.

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only, within rate limits. Own accounts and test data only; race-condition tests use small concurrency (10-50 requests) on non-destructive endpoints; never drain real balances or inventory. Check `checklist.json` for exclusions (some programs exclude DoS-adjacent or brute-force-adjacent logic tests).

## Run

1. Map money/state flows from `api-endpoints.txt` + JS: cart, checkout, payment, transfer, redeem, coupon, referral, vote, invite, subscription, refund → `logic-targets.txt`.
2. Value tampering: for each numeric/boolean field in those requests, try `-100`, `0`, `0.5`, `null`, `""`, huge values, wrong currency, wrong type (`"price":"0"`), duplicated params (HPP), extra fields (mass assignment).
3. Workflow: replay steps out of order, skip steps (call `confirm` before `init`), reuse completed steps, call the same step twice.
4. Race conditions: pick state-changing endpoint; capture request; fire 10-50 concurrent copies (Turbo Intruder `race-single-packet-attack` or curl `&` loops with precise timing); success = multiple 200s where one should succeed (double redeem, double vote, double spend). Verify by checking state (balance/count) afterwards.
5. One-time tokens (reset, invite, verify): reuse after success, concurrent use.
6. Rank **Leads** (flow, tamper/race, observed effect, financial impact estimate) in report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `logic-targets.txt`, `logic-leads.json` (`[{ "flow", "endpoint", "class": "tamper|race|workflow", "detail", "observed", "severity_hint" }]`), `logic-flaws.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
