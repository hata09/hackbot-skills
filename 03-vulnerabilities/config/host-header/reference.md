# host-header — Reference: vectors, impact matrix

Load on demand. PortSwigger Host header attacks topic, CWE-444.

## Vectors

`Host: evil.com`, `Host: app.target.com:1234`, `X-Forwarded-Host: evil.com`,
duplicated `Host:` headers, absolute-URI request line (`GET http://evil.com/ HTTP/1.1`),
`Host: app.target.com.evil.com`, `Host: app.target.com.` (trailing dot).

## Impact matrix

| Where Host is used | Impact |
|---|---|
| Password-reset / email links | reset poisoning → ATO (critical) |
| Cache key | cache poisoning (handoff cache-attacks) |
| Redirects (Location) | open redirect → phishing |
| vhost routing | access internal vhosts |
| CORS/allowlists built from Host | bypass |

## Tools

curl/Burp Repeater, collaborator for email-link inspection (own account), cache HIT checks.

## Best-in-field reading

See `../RESOURCES.md` (config).
