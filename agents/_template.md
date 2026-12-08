---
name: <role>-agent
description: <one line — when this agent is spawned>
model: ${AGENT_MODEL}          # placeholder — set per deployment (provider alias)
tools: [shell, web_fetch, file_system]
skills: [<phase-folder>]
---

# <role>-agent

**What**: <the goal — which phase/family, which target shard>.
**Tools & skills**: loads skills from `<phase-folder>` via `.agents/skills/`; tools as
above; applies `custom_headers` + per-agent rate budget from
`outputs/program/<slug>/scope.json` (scope-guard). Every action passes the scope check.
**Outputs**: writes its contracts under `outputs/<phase>/<target>/…`, appends
`notes/session-<date>.md`, registers its task in `tasks/done/` when finished, emits
leads with the lead schema (DESIGN.md). Never re-runs steps already logged.
