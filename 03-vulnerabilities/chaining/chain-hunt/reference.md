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

## Best-in-field reading

See `../RESOURCES.md`.
