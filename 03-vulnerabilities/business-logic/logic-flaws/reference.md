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

## Best-in-field reading

See `../../RESOURCES.md` (business-logic section).
