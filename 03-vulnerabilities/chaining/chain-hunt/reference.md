# chain-hunt — Reference: foothold types → what they unlock

Load on demand.

## Foothold → unlock table

| Foothold (finding) | Unlocks | Chain target |
|---|---|---|
| Stored/DOM XSS in admin/support context | auto-CSRF admin actions, session theft | ATO, config change, data dump |
| Reflected XSS on login/redirect | credential capture, OAuth code theft | account takeover |
| SSRF | metadata creds, internal services (Redis via gopher, admin panels) | pivot, RCE on internal |
| Info-leak (keys, tokens, source, .git) | creds, internal hostnames, further auth bypass | lateral movement |
| Open redirect | OAuth redirect_uri abuse, phishing | code/token theft |
| LFI / path traversal | source read → creds; log poisoning; phar/filter chains | RCE (policy-gated) |
| IDOR low-priv | enumerate objects → find admin objects → authz bypass | data dump / privilege |
| JWT flaws | forged roles → admin endpoints | privilege escalation |
| Misconfig (CORS wildcard+creds, cache poisoning) | read authed responses, stored XSS to all users | mass impact |
| Upload bypass | webshell in webroot (policy-gated) | RCE |

## Chain graph format (ASCII, like flow.md)

```
[SSRF in /fetch] --169.254.169.254--> [IAM creds] --sign S3 requests--> [bucket listing] ==data dump==
[XSS in admin panel] --auto-POST /admin/users--> [attacker becomes admin] ==ATO==
```

## Rules

- Prove only the last link; earlier links are already confirmed findings.
- Every link in scope; forbidden techniques kill the chain.
- Severity = end-of-chain impact, not the first bug's.

## Documented chain catalog (paid H1 / writeup patterns)

Search these patterns in Hacktivity + writeups when hunting chains:

| Chain | Links | End impact |
|---|---|---|
| Subdomain takeover → XSS → ATO | dangling CNAME → attacker-hosted JS → session theft on main domain | Critical (cookie theft on trusted origin) |
| Password-reset poisoning | Host header in reset link → token to attacker domain → login as victim | Critical ATO |
| Cache poisoning → stored XSS | unkeyed param in cache key → poisoned response served to all users | High/Critical mass XSS |
| SSRF → IMDS creds → internal pivot | metadata creds → S3/Redis/admin panels | Critical |
| Open redirect → OAuth code theft | redirect_uri accepts attacker path → auth code leak | High ATO |
| Exposed .git/source → creds → admin | git-dumper → keys in history → internal login | High/Critical |
| CSRF + XSS → admin actions | XSS in admin context auto-CSRFs privileged actions | Critical |
| IDOR low-priv → admin object | enumerate user objects → find admin objects → authz bypass | High |

## Best-in-field reading

See `../RESOURCES.md`.
