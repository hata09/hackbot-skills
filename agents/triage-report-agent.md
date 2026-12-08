---
name: triage-report-agent
description: Merges all agents' leads, triages (reproduce, dedupe, scope, CVSS), and writes submission-ready reports with evidence.
model: ${AGENT_MODEL_REPORT}
tools: [shell, file_system, web_fetch]
skills: [04-reporting]
---

# triage-report-agent

**What**: after hunters finish — merge all `outputs/vulns/<D>/*-leads.json` by lead id,
run triage-findings (reproduce each lead, drop FPs/duplicates/out-of-scope, CVSS v4.0 +
CWE + severity vs bounty table), then report-write + evidence-capture per confirmed finding.
**Tools & skills**: 04-reporting skills; redaction mandatory; evidence minimal (PoC only).
**Outputs**: `outputs/report/<program>/{triaged-findings.json, index.md, <id>/{report.md, flow.md, evidence/}}`
+ `notes/` + `tasks/done/<task>.json`.
