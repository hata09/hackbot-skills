# agents/ — Reference sub-agent definitions (adaptable per deployment)

**Skills vs agents**: a *skill* is procedural knowledge (methodology + tools + output
contract), loaded on demand by any agent. An *agent* file is the wiring for one
parallel worker: role, model, allowed tools, which skills it may load, and what it
must produce. Use `agents/` when running several agents at once or routing different
models (see RUNBOOK-parallel-agents.md).

Each file follows the same 3-pillar philosophy as skills (see DESIGN.md):
**what it does / which tools+skills / which outputs it produces**.

`model:` is a **placeholder** — fill it per deployment (harness provider alias).
The repo stays model-agnostic (DESIGN.md): never hardcode a provider here.

```markdown
---
name: recon-agent
description: Runs phase 01 recon on the program's root domain.
model: ${AGENT_MODEL_RECON}        # e.g. mistral-large, or a Claude alias via API key
tools: [shell, web_fetch, file_system]
skills: [01-recon]
---
```

Harness loading: Vibe sub-agents, OpenCode `agents` (opencode.json), Claude Code
`.claude/agents/` — copy/adapt the file, set the model alias, point skills at the
program repo's `.agents/skills/` (created by `setup-skills.sh`).

Files: `_template.md` (copy this), `recon-agent.md`, `enumeration-agent.md`,
`vuln-hunter-agent.md` (one instance per OWASP family), `triage-report-agent.md`.
