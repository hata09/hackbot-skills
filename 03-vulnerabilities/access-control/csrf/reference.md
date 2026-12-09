# csrf — Reference: test matrix, SameSite, PoC patterns

Load on demand. OWASP A05:2025 (CSRF folded), CWE-352, WSTG SESS-05/ATHZ… (CSRF tests).

## Per-endpoint test matrix

| Test | How |
|---|---|
| No token | remove csrf param/header entirely |
| Empty/invalid token | `""`, `null`, random string |
| Cross-session token | victim's endpoint + attacker's valid token |
| Token reuse | same token for two actions |
| Method override | POST→GET with params in query string |
| Content-Type tricks | `text/plain` / `application/json` body (no preflight) |
| SameSite gaps | cookie SameSite=Lax/None; state-changing GET |
| Token predictability | hash of email/username/timestamp? |

## PoC patterns (local page, own account only)

```html
<form action="https://app.target.com/api/email/change" method="POST">
  <input name="email" value="attacker@evil.com">
  <input type="submit">
</form>
<script>document.forms[0].submit()</script>
```
JSON CSRF needs CORS misconfig (see misconfig-hunt): fetch with `credentials:'include'` + `Content-Type: text/plain`.

## Tools

Burp Repeater (token tests), local `python3 -m http.server` for the PoC page, two test accounts, screenshot of the state change.

## Best-in-field reading

See `../RESOURCES.md` (access-control).
