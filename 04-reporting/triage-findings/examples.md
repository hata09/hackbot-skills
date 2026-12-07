# triage-findings — Examples

## Example 1 — Triage run over the session's leads

```bash
P=target-program
OUT=outputs/report/$P
mkdir -p $OUT
# leads were logged during hunting; re-validate each one:
# lead L1: SQLi error on /api/login  -> re-ran PoC -> 500 again  -> confirmed
# lead L2: same /api/login via ' OR 1=1 -> same root cause as L1 -> duplicate
# lead L3: self-XSS in profile bio    -> policy: not rewarded      -> dropped
# lead L4: IDOR on staging host        -> scope.json: not listed     -> dropped
```

## Example 2 — triaged-findings.json

```json
[
  {
    "id": "001-sqli-login",
    "title": "SQL injection in POST /api/login allows authentication bypass",
    "host": "app.target.com",
    "status": "confirmed",
    "severity": "critical",
    "cvss": "9.8 (CVSS:4.0/AV:N/AC:L/AT:N/PR:N/UI:N/VC:H/VI:H/VA:H/SC:N/SI:N/SA:N)",
    "cwe": "CWE-89",
    "leads_consumed": ["L1", "L2"]
  },
  { "id": "L3", "title": "Self-XSS in profile bio", "status": "dropped", "drop_reason": "not-rewarded" },
  { "id": "L4", "title": "IDOR on staging host", "status": "dropped", "drop_reason": "out-of-scope" }
]
```

## Example 3 — triage.md table

| ID | Title | Host | Status | Severity | CVSS | CWE |
|---|---|---|---|---|---|---|
| 001-sqli-login | SQLi in /api/login → auth bypass | app.target.com | confirmed | Critical | 9.8 | CWE-89 |
| — | Self-XSS in bio | app.target.com | dropped (not-rewarded) | — | — | — |

Log the triage run in `notes/session-<date>.md`; confirmed ids go to `report-write`.
