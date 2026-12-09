# captcha-bypass — Reference: flaw classes, test matrix, tools

Load on demand.

## Flaw classes

| Flaw | Test |
|---|---|
| Client-side-only validation | strip the check in devtools; call the action endpoint without a token |
| Token reusable | use the same token twice (sequential actions) |
| Token not bound | use a token from session A in session B |
| Predictable/sequential token | request several, diff |
| No expiry | wait past TTL, replay |
| Missing on API endpoint | call the action API directly without captcha (UI-only protection) |
| Response judged client-side | flip the success field in the intercepted response |

## Tools

Burp Repeater (omit/replay/flip), curl for direct API calls, jq to parse token fields, small python script for sequential-token prediction.

## Rules

- Small number of requests (prove non-enforcement, don't flood).
- No third-party solving services unless the program policy explicitly allows.
- Own accounts only; respect rate limits and custom headers.

## Best-in-field reading

See `../RESOURCES.md` (authentication).
