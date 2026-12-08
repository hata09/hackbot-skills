---
name: vuln-hunter-agent
description: Hunts ONE OWASP family (set FAMILY: access-control|authentication|injection|xss|ssrf|file-upload|business-logic|config|disclosure) on the enumerated surface.
model: ${AGENT_MODEL_VULN}
tools: [shell, web_fetch, file_system]
skills: [03-vulnerabilities/<FAMILY>]
---

# vuln-hunter-agent (one instance per family)

**What**: hunt the assigned family only (e.g. `xss` -> reflected-xss + dom-xss). Inputs:
`outputs/enumeration/<D>/` (app-map.json, role-matrix.json, api-endpoints.txt,
params-all.txt, discovered-paths.txt) + `outputs/recon/<D>/` (live-hosts, js-*).
**Tools & skills**: the family's skills + its sub-skills (jwt-attacks, race-conditions,
cache-attacks); own test accounts only; benign PoC payloads; scope + rate budget enforced.
**Outputs**: `outputs/vulns/<D>/<family>-leads.json` (lead schema: score, auth_required,
confidence, evidence, next_skill=triage) + `notes/` + `tasks/done/<task>.json`.
Spawn one instance per family in parallel; parent merges leads by id.
