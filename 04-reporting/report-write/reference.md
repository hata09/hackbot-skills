# report-write — Reference: report template, CVSS, severity mapping

Load on demand.

## Submission-ready report template (`report.md`)

```markdown
# <Title: bug class + location, e.g. "SQL injection in login allows auth bypass">

## Summary
2-3 lines: what the bug is, where, and the real-world impact.

## Vulnerability details
- URL: https://app.target.com/api/login
- Parameter: username (JSON body)
- HTTP method: POST
- Type: SQL Injection (CWE-89)
- Severity: Critical — CVSS v4.0: 9.x (vector string)

## Steps to reproduce
1. ... (self-tested: re-run exactly these steps before submitting)
2. ...
Each step references evidence: `evidence/01-request.md`, `evidence/01-response.md`, `evidence/01-login-page.png`

## Proof of concept
See `evidence/` (numbered in attack order) and `flow.md` for the request/page/action chain.
Screenshots: `evidence/03-poc-screenshot.png`

## Impact
An unauthenticated attacker can:
1. ...
Affected users: ... Worst case: ...

## Remediation
1. Use parameterized queries / ORM bindings ...
```

## Rules that get reports paid

- No PoC (screenshots + request/response + curl) → closed immediately.
- Vague title ("SQLi found") → deprioritized. Title = class + location.
- Test your own steps; non-reproducible → closed.
- Severity must match the program's bounty table (`outputs/program/<slug>/checklist.json`); overestimating destroys credibility.

## CVSS

- Default: **CVSS v4.0** via the FIRST calculator (first.org/cvss/calculator/4.0) — current standard; record the vector string in the report.
- v4.0 changes vs v3.1: **Scope metric retired**; new/renamed base metrics — Attack Vector (AV), Attack Complexity (AC), Privileges Required (PR), User Interaction (UI), plus Vulnerable/Subsequent system CIA (VC/VI/VA, SC/SI/SA). Practically: state AV/PR/UI explicitly in the impact section so triagers can reproduce the score.
- Use v3.1 only if the program explicitly requires it. Never mix scores in one report.
- Map severity to the program's bounty table (`checklist.json`) before submitting; add a one-line severity rationale tied to the policy.

## Report quality checklist (HackerOne guidance)

- Reproducible from the steps alone (self-test before submitting).
- PoC uses only authorized assets, non-destructive; screenshots/video only when they clarify.
- Impact states C/I/A + privilege/financial/user-account consequences, and "affected users / worst case".
- Severity rationale tied to program policy or CVSS.

## Best-in-field reading

See `../RESOURCES.md`.
