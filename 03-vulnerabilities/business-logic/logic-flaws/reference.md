# logic-flaws — Reference: tamper checklist, race testing, tools

Load on demand. OWASP A04 Insecure Design + WSTG 10-Business-Logic-Testing, CWE-841/362/367.

## Tamper checklist (per field in state-changing requests)

- Numeric: `-100`, `0`, `0.0001`, `999999999`, `1e10`, `"5"` (string), `null`, `[]`, `{}`
- Currency: switch `USD`→`EUR` or lowercase; zero-decimal currencies with decimals
- Boolean flags: `"premium": true`, `"is_admin": true`, flip existing false→true
- IDs: other user's ID (hands off to idor-hunt), other product's price ID
- HPP: `price=10&price=0.01`; mass assignment: add `role`, `discount`, `balance` fields

## Race-condition testing

1. Identify check-then-use endpoints: redeem, transfer, vote, checkout, reserve, one-time tokens.
2. Capture the request in Burp; Turbo Intruder → `race-single-packet-attack` (Burp 2023.9+ built-in) or `race.py` scripts; else `seq 1 30 | xargs -P30 -I{} curl ...`.
3. Send 10-50 concurrent identical requests.
4. Verify effect server-side: balance/count/votes — multiple successes = confirmed.
5. Keep concurrency small on production; log rates.

## Workflow abuse

- Skip steps (confirm before init), repeat steps, out-of-order, replay after completion, parallel sessions, cancel-after-charge.

## Tools

| Tool | Role |
|---|---|
| Burp Turbo Intruder / single-packet attack | precise race conditions |
| curl + xargs -P | quick concurrency |
| Burp Repeater + Sequencer | step replay, token reuse |
| Arjun/x8 | hidden fields worth tampering (see 02-enumeration) |

## High-yield tamper targets (per workflow)

- **Money flows**: negative/fractional/zero amounts, client-side `price`/`amount` in body, currency confusion, rounding; wallet/balance endpoints (PUT with attacker value).
- **Workflow order**: skip steps (pay→ship→confirm), replay steps, parallel requests; state fields in client (`status=paid`).
- **One-time assets**: coupon/referral/vote/redeem codes — reuse, race (see race-conditions), cross-account.
- **Type confusion**: string vs int IDs, arrays where scalar expected (`{"id":[1,2]}`, `{"role":["admin"]}`), HPP (`?id=1&id=2`).
- Every tamper: record expected-vs-got and whether the change persisted server-side.

## Best-in-field reading

See `../RESOURCES.md` (this family).
