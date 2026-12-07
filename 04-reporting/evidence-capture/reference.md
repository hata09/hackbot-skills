# evidence-capture — Reference: folder layout, MD formats, capture commands

Load on demand.

## Folder layout (the contract)

```
outputs/report/<program-slug>/
├── index.md                     # links to every finding report
├── triage.md / triaged-findings.json
└── 001-sqli-login/              # one folder per confirmed finding (<id> from triage)
    ├── report.md                # submission-ready report
    ├── flow.md                  # ASCII graph: pages -> actions -> requests -> impact
    └── evidence/
        ├── 01-request.md        # step 1: curl + request
        ├── 01-response.md       # step 1: status + headers + body excerpt
        ├── 01-login-page.png    # screenshot of the page/action
        ├── 02-request.md        # step 2 ...
        ├── 02-response.md
        └── 03-poc-screenshot.png
```

Numbering follows the attack chain order — a triager must be able to replay top to bottom.

## Request MD format (`NN-request.md`)

```markdown
# Step NN — POST /api/login (SQLi probe)

Finding: 001-sqli-login

## Command (ready to run)
```bash
curl -i -X POST 'https://app.target.com/api/login' \
  -H 'Content-Type: application/json' \
  -d '{"username":"admin'"'"'--","password":"x"}'
```

## Raw request
```
POST /api/login HTTP/2
Host: app.target.com
Content-Type: application/json

{"username":"admin'--","password":"x"}
```
```

## Response MD format (`NN-response.md`)

```markdown
# Step NN — response

```
HTTP/2 500 Internal Server Error
content-type: text/html

... excerpt of the SQL error (relevant lines only) ...
```

**What it proves**: error-based SQLi — DB error leaked in response.
See screenshot: `03-poc-screenshot.png`
```

## Screenshot capture

- Browser: full-page screenshot showing the action AND the impact (e.g. logged-in admin panel). Chromium headless: `chromium --headless --screenshot=out.png --window-size=1440,900 'https://...'`. Or gowitness: `gowitness screenshot -u https://... -o out.png` (`go install -v github.com/sensepost/gowitness@latest`).
- Tool output (Burp/nuclei): screenshot the relevant request/response pane.
- Naming: `NN-<slug>.png`, referenced from the step's request/response MD.

## flow.md ASCII graph conventions

Nodes: `[page]`, `(action)`, `<request NN>` (links to `evidence/NN-request.md`), `--response NN-->`, `==impact==`. Example:

```
[GET /login page] --renders form--> (user submits credentials)
      |
      v
<POST /login  01> --500 SQL error--> <resp 01>  (evidence/01-*.md)
      |                                  \-- confirms SQLi
      v
<POST /login  02> --200 + admin session--> <resp 02>  (evidence/02-*.md)
      |
      v
[GET /admin] ==auth bypass== admin panel (evidence/03-poc-screenshot.png)
```

## Redaction rules (mandatory)

- Cookies/tokens/secrets → `REDACTED` (keep header name).
- Other users' data in responses → excerpt only the lines proving the bug.
- Never save full response bodies with PII; excerpt.

## Best-in-field reading

See `../RESOURCES.md`.
