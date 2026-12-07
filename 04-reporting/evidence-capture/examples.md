# evidence-capture — Examples

Finding `001-sqli-login`, program `target-program`.

## Example 1 — Capture a request/response pair as MD

```bash
F=outputs/report/target-program/001-sqli-login/evidence
mkdir -p $F

# request: replay with curl, save verbose output
curl -sv -X POST 'https://app.target.com/api/login' \
  -H 'Content-Type: application/json' \
  -d '{"username":"admin'"'"'--","password":"x"}' \
  -o /tmp/resp.html -D /tmp/resp.headers 2> /tmp/req.txt

# write the two MD files following evidence-capture/reference.md formats
# (command block, raw request from /tmp/req.txt, status+headers from
#  /tmp/resp.headers, body excerpt from /tmp/resp.html)
```

## Example 2 — Screenshot with headless chromium / gowitness

```bash
chromium --headless --disable-gpu --screenshot=$F/03-poc-screenshot.png \
  --window-size=1440,900 'https://app.target.com/admin' 2>/dev/null
# or: gowitness screenshot -u 'https://app.target.com/admin' -o $F/03-poc-screenshot.png
```

## Example 3 — Redaction check before saving

```bash
grep -iE 'set-cookie|authorization|token' $F/*.md /tmp/resp.headers \
  | sed -E 's/(: ).{8,}.*/\1REDACTED/'   # verify, then edit files so no raw value remains
```

Reference every PNG from the step's MD files and from `report.md`; log the captured set in `notes/session-<date>.md`.
