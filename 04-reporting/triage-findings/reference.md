# triage-findings — Reference: triage decision table, CVSS/CWE pointers

Load on demand.

## Decision table per lead

| Check | Pass | Fail action |
|---|---|---|
| Reproduces exactly as written (re-run yourself) | keep | drop: `not-reproduced` (or `flaky`) |
| Host matches `scope.json` | keep | drop: `out-of-scope` |
| Bug class in policy "not rewarded" list | — | drop: `not-rewarded` |
| Same root cause as an existing finding | merge | dedupe into the first finding's id |
| Evidence captured (req/resp/screenshot) | keep | move to `report-write` backlog: `needs-evidence` |
| Severity matches bounty table reality | keep | adjust severity, note why |

## Scoring pointers

- CVSS v4.0 via FIRST calculator (first.org/cvss/calculator/4.0); v3.1 only if the program requires it.
- CWE id per bug class: CWE-89 SQLi, CWE-79 XSS, CWE-918 SSRF, CWE-639 IDOR/BOLA, CWE-287 auth, CWE-352 CSRF, CWE-22 path traversal, CWE-78 command injection, CWE-200 info exposure.
- Severity sanity: match against `outputs/program/<slug>/checklist.json` bounty table.

## Output statuses

`confirmed` (→ report-write), `dropped` with `drop_reason` in {not-reproduced, flaky, out-of-scope, not-rewarded, duplicate}, `needs-evidence`.

## Best-in-field reading

See `../RESOURCES.md`.
