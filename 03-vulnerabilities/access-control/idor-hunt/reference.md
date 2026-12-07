# idor-hunt — Reference: techniques, tools, wordlists

Load on demand.

## ID reference patterns to hunt

- URL path: `/api/users/123/orders`, `/invoices/456/download`
- Query: `?id=`, `?user=`, `?doc=`, `?file=`
- JSON body: `{"user_id": ..., "orderId": ..., "owner": ...}` — swap whole objects, not just scalars
- Headers/cookies carrying IDs (decode first)
- Filenames: `?file=report.pdf`, `/uploads/<name>`

## Tools

| Tool | Role | Install/usage |
|---|---|---|
| Burp Suite Community/Pro | Capture + Repeater (manual swap) + Intruder (small ID ranges, off-peak, throttled) | burpsuite; Intruder: positions on ID, payloads 1-50 + other account's IDs |
| Autorize (BApp) | Auto-replays requests with a second (low-priv) session → flags authz diffs | BApp Store → Autorize |
| GAP (BApp) | Analyze proxy history, find similar endpoints/params | BApp Store → GAP |
| Turbo Intruder (BApp) | Fast ID fuzzing with throttling | BApp Store |
| ZAP | Free alternative: context-based access-control scan | zaproxy.org |
| arjun / x8 | Hidden params that take IDs | see 02-enumeration |
| curl | Final manual confirmation of every lead | `curl -i -b 'session=B' 'https://app.target.com/api/users/123'` |

## Confirmed-bug indicators

- 200 + response contains the *other* account's data (email/phone/name/address of account B) → confirmed IDOR.
- State-changing verbs succeed cross-account (PUT/DELETE on B's object) → higher severity.
- Baseline diff: same request as owner returns 200; as attacker returns 403 → not vulnerable.

## Severity hints

- Read of another user's PII → High/Critical. Write/delete of another user's object → Critical.
- Scale (all sequential IDs readable) raises impact — note the ID space size.

## Best-in-field reading

See `../../RESOURCES.md` (access-control section).
