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

## Model selection matters — route by role

Model choice changes results: reasoning depth drives vuln chaining and false-positive
filtering; tool-use reliability drives whether recon pipelines actually run; context
window drives how much JS/recon output an agent can hold; cost/latency drives how many
parallel agents you can afford.

| Agent role | What matters | Typical pick |
|---|---|---|
| recon / enumeration (recon-agent, enumeration-agent) | tool-call reliability, speed, cost — volume work | fast/cheap model (e.g. mistral-small/medium, haiku-class) |
| vuln hunters (vuln-hunter-agent) | reasoning, chaining, careful scope adherence | strongest reasoning model you have (large/sonnet-class) |
| triage / report (triage-report-agent) | precision, CVSS judgment, redaction discipline | strongest reasoning model |
| js-analysis heavy parsing | big context window for bundles | model with largest context |

Rule of thumb: spend your best model on 03/04 (hunting, triage, reporting), not on
01/02 volume work. Measure on a lab first: same lab, two models, compare
confirmed-findings count and FP rate before rolling out.

## Concrete assignment per agent file

| Agent file | Role | Recommended model class | Example aliases (Vibe config.toml) |
|---|---|---|---|
| `recon-agent.md` | volume recon, tool-heavy pipelines | fast + reliable tool-use | `mistral-medium-latest`, `mistral-small-latest` |
| `enumeration-agent.md` | crawling/fuzzing volume | fast, good tool-use | `mistral-medium-latest` |
| `vuln-hunter-agent.md` | reasoning, chaining, scope discipline | strongest reasoning | `magistral-large-latest` (Mistral reasoning), `claude-opus-4-5` / `claude-sonnet-4-5` via API key, `gpt-5` |
| `triage-report-agent.md` | precision, CVSS, redaction | strongest reasoning | same as hunters |
| js-analysis (inside recon) | huge bundles in context | largest context window | `mistral-large-latest` (1M ctx class) |

## Vibe config example (aliases referenced by the `model:` placeholders)

```toml
# ~/.vibe/config.toml
active_model = "mistral-large"
[[models]] name = "mistral-large" provider = "mistral" alias = "large"
[[models]] name = "mistral-medium-latest" provider = "mistral" alias = "medium"
[[models]] name = "magistral-large-latest" provider = "mistral" alias = "reason"
[[providers]] name = "anthropic" api_base = "https://api.anthropic.com/v1"
  api_key_env_var = "ANTHROPIC_API_KEY" api_style = "anthropic" backend = "generic"
[[models]] name = "claude-sonnet-4-5" provider = "anthropic" alias = "sonnet"
[[models]] name = "claude-opus-4-5" provider = "anthropic" alias = "opus"
```

Then in each agent file set e.g. `model: reason` for hunters, `model: medium` for
recon/enum. Swap aliases per program budget — the point is the *role routing*, not the
specific vendor name.

Files: `_template.md` (copy this), `recon-agent.md`, `enumeration-agent.md`,
`vuln-hunter-agent.md` (one instance per OWASP family), `triage-report-agent.md`.
