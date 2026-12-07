---
name: session-resume
description: Resume work on a program across sessions/agents — load scope.json + checklist.json, scan outputs/ and notes/, and produce a session brief (what's done, open leads, dead ends) so no covered ground is re-fetched. Use at the start of EVERY session on an existing program copy, right after scope-guard, when the task mentions "resume", "continue", "what was done", "session brief" or "catch up".
---

# session-resume

A program copy accumulates state across sessions and agents: `outputs/` holds the machine-readable artifacts, `notes/` the append-only human log. Resuming means reconstructing the current picture before doing anything new — scope in force, phases completed, open leads, dead ends — and writing it as a short **session brief** the agent keeps in context. Never re-run a step already logged in `notes/`.

## Run

1. Load `outputs/program/<slug>/scope.json` + `checklist.json`; if `scope_date` changed, re-run `scope-guard` first (policy updated). Confirm `custom_headers` + `rate_limits` in force.
2. Inventory `outputs/` (`ls -R`) → which phases have artifacts for which target.
3. Read the tails of `notes/session-*.md` → dead ends, gotchas, rates already used.
4. Load cumulative state: `live-hosts.txt`, `api-endpoints.txt`, `params-all.txt`, `app-map.json`, all `*-leads.json`, `triaged-findings.json`.
5. Write `notes/session-<date>.md` opening entry + `outputs/report/<slug>/session-brief-<date>.md`: scope summary, phases done, open leads ranked (lead schema), dead ends, next recommended skill per FLOW.md.
6. Continue from the highest phase with outputs; hand file paths (not raw context) to any sub-agent.

## Outputs

`notes/session-<date>.md` (append), `outputs/report/<program-slug>/session-brief-<date>.md`.

**Consumed by**: every skill (as the session's starting context). Protocol details: `FLOW.md` "Context sharing"; details here: `reference.md`; examples: `examples.md`.
