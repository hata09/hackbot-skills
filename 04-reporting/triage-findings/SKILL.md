---
name: triage-findings
description: Validate every lead from the hunting phases — reproduce it, eliminate false positives, deduplicate, check scope, assign severity/CVSS — into a clean triaged findings list. Use when the task mentions "triage", "validate findings", "dedupe", "false positives", "which bugs to report" or before writing reports.
---

# triage-findings

Not every lead is a bug: some don't reproduce, some are duplicates of the same root cause, some are out of scope or not rewarded by the policy (self-XSS, missing headers...). Triage turns the raw lead pile from `notes/` and phase outputs into a small list of confirmed, in-scope, deduplicated findings — each with severity and CVSS — ready for `report-write`. A finding that cannot be reproduced by its own steps is dropped, not reported.

## Scope guard

Load `outputs/program/<slug>/scope.json` via `scope-guard` rules; drop any lead on an out-of-scope host. Cross-check against `policy-checklist.json` "not rewarded" classes. Reproduction must respect rate limits and forbidden techniques.

## Run

1. Gather leads: `notes/session-*.md`, `outputs/recon|enumeration/<D>/*.json` Leads sections, hunting-phase outputs.
2. For each lead: re-run the PoC steps yourself exactly as written; record result (reproduced / not reproduced / flaky).
3. Dedupe by root cause (same endpoint+param+bug class = one finding); merge evidence.
4. Scope check per `scope.json`; policy check per `checklist.json` (not-rewarded classes → dropped with reason).
5. Score: severity + CVSS v4.0 (FIRST calculator; v3.1 only if the program asks) + CWE id.
6. Write the triaged list ranked by severity; each confirmed finding gets an id `NNN-slug` used as its report folder name.

## Outputs

Under `outputs/report/<program-slug>/`: `triage.md` (table: id, title, host, status, severity, CVSS, CWE, evidence ref), `triaged-findings.json` (`[{ "id", "title", "host", "status": "confirmed|dropped", "drop_reason", "severity", "cvss", "cwe", "leads_consumed": [...] }]`); append to `notes/`.

**Feeds**: `report-write` consumes `triaged-findings.json` (confirmed only). Details: `reference.md`; examples: `examples.md`.
