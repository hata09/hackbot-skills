# 403-bypass — Reference: variant lists, header table, tools

Load on demand.

## Path variant wordlist (per protected path P)

```
P, P/, P., P%2e, //P, /./P, P/./, P/../P, P%00, P;.js, ;/P
upper/lower/mixed case, URL-encoded chars (%61...), double-encoded (%2561), unicode
```

## Proxy-trust headers (test individually + combos)

`X-Forwarded-For: 127.0.0.1`, `X-Real-IP`, `X-Client-IP`, `X-Originating-IP`,
`X-Remote-IP`, `X-Remote-Addr`, `X-Custom-IP-Authorization`, `True-Client-IP`,
`Forwarded: for=127.0.0.1`, `X-Original-URL: <path>`, `X-Rewrite-URL: <path>`.

## Tools

| Tool | Role |
|---|---|
| ffuf | variant fuzzing per path (`-w` variant wordlist, low rate) |
| curl | manual confirmation of each bypass |
| Burp Repeater | method tampering, header combos |

## Rules

- Baseline first (anon + low-priv), then variants; record all statuses.
- A bypass counts only if the protected resource is actually returned (200 + content), not a different error page.

## Best-in-field reading

See `../RESOURCES.md` (access-control).
