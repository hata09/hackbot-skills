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

## Severity calibration (mandatory, makes runs comparable)

Model/run judgment drifts at the medium/high boundary and on chain-end severity. To
objectify it:

1. After scoring, pick a **fixed sample of 10 confirmed findings** (mix of CWE
   families, include every chain) and re-score them with the official FIRST CVSS v4.0
   calculator (first.org/cvss/calculator/4.0), recording the vector string.
2. Compare agent severity vs calculator band (none 0 / low 0.1-3.9 / medium 4.0-6.9 /
   high 7.0-8.9 / critical 9.0-10.0). Any finding off by more than one band gets a
   `calibration_note` (why the agent diverged: chain end-impact, mass reachability,
   auth context) and the severity is adjusted unless the note justifies it.
3. Write the sample + vectors to `outputs/report/<slug>/calibration.json` so the
   next run (or another model) can be compared apples-to-apples.

## Best-in-field reading

See `../RESOURCES.md`.
