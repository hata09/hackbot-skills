# app-mapping — Tool reference

Load on demand.

## Tools

| Tool | Role | Usage |
|---|---|---|
| katana | Crawl pages/forms/JS per host | `katana -u https://app.target.com -d 3 -jc -js-crawl -rate-limit 20 -o crawl.txt` |
| httpx | Probe/triage crawled URLs | `httpx -l crawl.txt -status-code -title -mc 200,401,403 -json -o crawl-triaged.json` |
| jq / rg | Parse inventories into feature clusters | `rg '^/api/([a-z]+)' api-endpoints.txt \| sort -u` |
| curl + Burp | Manual walk of key flows (login, checkout, reset) with two accounts | capture each step's request/response |
| chromium headless | Render SPA routes if crawling misses them | `--dump-dom` |

## What to extract per flow

For each workflow (login, register, password reset, checkout, profile, admin, upload, export): the ordered steps, the request (method, endpoint, params/body fields, auth header), the state change (cookie, token, redirect), and the services involved. ASCII graph per flow in `flows.md`:

```
[GET /login] --form--> (submit credentials)
   v
[POST /auth/login] --200 + Set-Cookie session--> [GET /dashboard]
   |                                            |
   +-- wrong creds: 401 generic? (user-enum check)
```

## Role matrix

`role-matrix.json`: `{ "features": [{ "name", "endpoint", "anon": 401, "user": 200, "admin": 200 }] }` — anomalies (user can reach admin feature) are first leads → `broken-authz`.

## Best-in-field reading

See `../RESOURCES.md`.
