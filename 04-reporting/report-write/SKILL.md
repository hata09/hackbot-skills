---
name: report-write
description: Turn each confirmed finding into a submission-ready report — Summary, Vulnerability Details, Steps to Reproduce, PoC evidence, Impact, Remediation — organized in a per-finding folder with numbered request/response Markdown files, screenshots, and an ASCII flow graph linking pages, actions and requests. Use when the task mentions "write report", "submit finding", "PoC", "evidence", "bug report" or "submission".
---

# report-write

A report without a PoC gets closed immediately: every confirmed finding needs screenshots and the exact request/response, in a folder the triager can walk through in order. Structure each report exactly as programs expect (Summary → Details → Steps to Reproduce → PoC → Impact → Remediation), test your own reproduction steps before writing them, and never overestimate severity — credibility with triagers is everything. Alongside the report, keep an ASCII flow graph (`flow.md`) showing how pages, user actions and HTTP requests chain into the exploit.

## Scope guard

Load `scope.json` via `scope-guard`; only confirmed findings on in-scope hosts (from `triage-findings`) get reports. Evidence must contain no data beyond the minimum PoC (redact other users' data, tokens; never include real secrets).

## Run

1. Input: `triaged-findings.json` (status=confirmed). Create `outputs/report/<program-slug>/<id>/`.
2. Capture evidence per finding via sub-skill `evidence-capture`: `evidence/NN-request.md`, `evidence/NN-response.md`, screenshots `evidence/NN-*.png`.
3. Write `flow.md`: ASCII graph of the chain — pages → actions → requests → responses → impact — each node referencing its evidence file.
4. Write `report.md` per the template in `reference.md` (Summary 2-3 lines; Details: URL, parameter, method, type, severity, CWE, CVSS v4.0; Steps to Reproduce numbered, self-tested; PoC pointing at evidence/; Impact: attacker can..., affected users, worst case; Remediation).
5. Sanity pass: re-run the steps from the report alone; fix anything that doesn't reproduce; check severity against the program's bounty table.
6. Index all reports in `outputs/report/<program-slug>/index.md`; log in `notes/`.

## Outputs

Under `outputs/report/<program-slug>/`: `index.md`, `triaged-findings.json` (from triage), and per finding `<id>/report.md`, `<id>/flow.md`, `<id>/evidence/` (NN-request.md, NN-response.md, NN-*.png); append to `notes/`.

**Consumed by**: the operator submits `report.md` + `evidence/` to the program. Details: `reference.md`; examples: `examples.md`.
