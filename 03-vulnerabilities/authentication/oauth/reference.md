# oauth — Reference: flow map, attack table, standards

Load on demand. RFC 6749/9700 (BCP, Jan 2025: exact redirect_uri matching), RFC 7636 (PKCE), PortSwigger OAuth topic, OWASP OAuth cheat sheet.

## Attack table

| Flaw | Test |
|---|---|
| redirect_uri loose | prefix/wildcard/open-redirect/`//evil.com`/encoded → capture code |
| missing state | CSRF login PoC (auto-submit authorize URL) |
| code reuse | exchange same code twice |
| no PKCE + code leak | intercept via redirect_uri → exchange without secret |
| implicit flow | `response_type=token` → token in URL fragment (Referer/history leak) |
| scope escalation | request extra scopes, check enforcement |
| account linking | link with provider email unverified → pre-account takeover (own accounts) |
| client_secret in SPA | public client leaking secret |

## Tools

Burp (intercept flow), curl for token endpoint, `/.well-known/openid-configuration` + `/.well-known/oauth-authorization-server`, jwt_tool for id_token analysis (nonce, aud, iss).

## Best-in-field reading

See `../RESOURCES.md` (authentication).
