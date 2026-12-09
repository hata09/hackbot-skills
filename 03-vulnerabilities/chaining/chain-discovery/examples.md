# chain-discovery — Examples

Confirmed on Juice Shop lab: SQLi auth bypass (JWT admin), 2FA secret disclosure, FTP
null-byte 403 bypass, stored XSS in complaints, IDOR on baskets.

```markdown
# chain-discovery.md (excerpt)

## Finding F-002 — SQLi auth bypass → JWT admin
Primitive: forge identity / read users table.
Corpus search: "SQLi to admin JWT chain writeup", "SQLi INTO OUTFILE juice shop".
Candidates:
- C1: SQLi → SELECT tokens/secrets from DB → forge JWT (kept: /api/Users readable, jwt-attacks confirmed)
- C2: SQLi → INTO OUTFILE webshell (REJECTED: forbidden technique + lab policy, and DB user lacks FILE priv — verified)

## Finding F-014 — 2FA secret disclosure
Primitive: bypass 2FA for any account.
Search: "TOTP secret leak → account takeover chain", h1 reports "2fa bypass".
Candidates:
- C3: leaked TOTP secret → login as victim → basket IDOR → cross-user order read (kept, all links in scope)
- C4: TOTP secret → SMS fallback social engineering (REJECTED: forbidden technique)

## Finding F-013 — FTP null-byte 403 bypass
Primitive: read protected files.
Search: "null byte bypass → backup file → creds chain".
Candidates:
- C5: null-byte → /ftp forgottenDevBackup → source → hardcoded creds → login (kept)
```

Lead entry:

```json
{ "chain": ["F-014","idor-hunt:L7"], "path": "2FA secret leak → victim login → basket IDOR → cross-user orders",
  "source_urls": ["https://hackerone.com/reports/...", "https://book.hacktricks.xyz/..."],
  "links": [{"skill":"authentication/broken-auth","feasible":true}, {"skill":"access-control/idor-hunt","feasible":true}],
  "status": "kept", "severity_hint": "critical" }
```

Rejected chains are logged with their reason — that's the proof the search happened.
