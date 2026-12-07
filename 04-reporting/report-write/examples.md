# report-write — Examples

Input: `outputs/report/target-program/triaged-findings.json` with `001-sqli-login` confirmed.

## Example 1 — Folder + evidence + report

```bash
P=target-program
F=outputs/report/$P/001-sqli-login
mkdir -p $F/evidence

# capture steps as MD (see evidence-capture/reference.md for the exact format)
cat > $F/evidence/01-request.md <<'EOF'
# Step 1 — POST /api/login (normal login, baseline)
## Command
```bash
curl -i -X POST 'https://app.target.com/api/login' -H 'Content-Type: application/json' \
  -d '{"username":"admin","password":"wrong"}'
```
EOF
# ... 01-response.md, 02-request.md (SQLi probe), 02-response.md (500 + SQL error),
# 03-poc-screenshot.png (admin panel after bypass)

# flow graph
cat > $F/flow.md <<'EOF'
# Attack flow — 001-sqli-login

[GET /login page]
      |  (user submits credentials)
      v
<POST /api/login 01> --401--> <resp 01>   evidence/01-*.md
      |
      v
<POST /api/login 02> --500 SQL error--> <resp 02>   evidence/02-*.md  \-- confirms SQLi
      |
      v
<POST /api/login 03> --200 + admin session--> <resp 03>
      |
      v
[GET /admin] ==auth bypass== admin panel   evidence/03-poc-screenshot.png
EOF
```

## Example 2 — report.md (filled template from reference.md)

Summary → Details (URL/param/method/CWE-89/Critical/CVSS 4.0 9.8) → Steps to Reproduce (1. open /login … 4. land on /admin) with evidence links → PoC → Impact → Remediation.

## Example 3 — index.md

```markdown
# Findings — target-program
- [001-sqli-login](001-sqli-login/report.md) — Critical, CVSS 9.8, CWE-89 — confirmed
```

Re-run the report's own steps once more before marking ready; log in `notes/session-<date>.md`.
