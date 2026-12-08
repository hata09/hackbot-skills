# RUNBOOK — Running agents in parallel (labs & official programs)

How to set up and run several agents at once against the same program without
stepping on each other. Everything below builds on the existing contracts:
`scope.json`, `outputs/`, `notes/`, `tasks/`, `session-resume`, `FLOW.md`.

## 0. Choosing the agent harness

Our skills follow the **Agent Skills open standard** (agentskills.io, SKILL.md +
progressive disclosure via `.agents/skills/`) — they load as-is into any compliant
harness. For multi-model (Mistral tokens + Claude) with parallel agents and shell:

- **Mistral Vibe CLI** (this repo's home): `~/.vibe/.env` holds `MISTRAL_API_KEY`;
  `~/.vibe/config.toml` adds any provider — example for an extra API-key provider
  (Anthropic API, OpenRouter, …):

  ```toml
  active_model = "mistral-large"
  [[providers]] name = "anthropic" api_base = "https://api.anthropic.com/v1"
    api_key_env_var = "ANTHROPIC_API_KEY" api_style = "anthropic" backend = "generic"
  [[models]] name = "claude-sonnet-4-5" provider = "anthropic" alias = "claude"
  ```

  Sub-agents (parallel hunts) are native. Run it on the machine where the labs are
  reachable (your server, or locally through the SSH reverse tunnel).
  Note: vendor CLIs generally accept **API keys**, not subscription logins — Claude
  Pro/Max login was pulled from most harnesses; use a Claude API key or OpenRouter.
- **OpenCode** (opencode.ai): `opencode.json` with several `providers`/`models`, a
  model **per agent**, reads `.agents/skills/` directly, native parallel agents.
  Good when you want explicit per-agent model routing.
- **OpenHands**: sandboxed, headless, CI-friendly — for unattended long runs.

Pick one harness per program copy; the repo + `setup-skills.sh` work identically in all.

**Sub-agent definitions** live in [`agents/`](agents/README.md): one adaptable file per
role (recon / enumeration / vuln-hunter per family / triage-report), each following the
3-pillar philosophy (what / tools+skills / outputs) with a `model:` **placeholder** to
fill per deployment — the repo stays model-agnostic.

## 1. One program = one repo copy

```bash
git clone <this-repo> <program-slug> && cd <program-slug>
./setup-skills.sh                       # expose skills to the agent runtime
# fill prompts/program-onboarding.md (policy URL, handle, contact email, specifics)
# and hand it to the agent -> scope-guard produces outputs/program/<slug>/scope.json
```

- **Official program**: onboarding prompt with the real policy URL; `scope-guard`
  extracts scope + `custom_headers` (mandated UA) + `rate_limits`. Non-negotiable.
- **Lab** (PortSwigger Academy, DVWA, Juice Shop): write a minimal lab `scope.json`
  yourself (example in README "Testing the skills on labs") with the lab host in scope.

## 2. Two topology options

### A. Shared clone, multiple agent sessions (simplest — labs & small programs)

One clone on a shared machine/filesystem; each agent runs as its own session
(tmux panes, Vibe sub-agents, separate terminals). Coordination is purely by files:

```
<program>/tasks/pending/<task>.json   ← agents claim a task (mv to doing/)
<program>/tasks/doing/<task>.json
<program>/tasks/done/<task>.json       ← result + outputs paths recorded
```

Rules: claim before you work (no duplicate testing); append-only `notes/`; every agent
runs `session-resume` at start; every action passes `scope.json` (scope-guard).

### B. One clone per agent + git merge (official programs, isolation)

```bash
# operator prepares the program repo once, pushes to a shared remote
# each agent:
git clone <program-remote> && cd <program-slug>
git checkout -b agent/<name>-<axis>     # e.g. agent/recon, agent/xss, agent/api
./setup-skills.sh
# ... work, commit outputs/ + notes/ on the branch ...
git push -u origin agent/<name>-<axis>
# operator merges branches into the program main; leads merge by id (dedupe), notes append
```

Use B when agents run on different machines or when you want reviewable isolation.
A git worktree per agent is *not* suitable for sharing `outputs/` (worktrees split the
working tree) — use it only for read-only reference checkouts.

## 3. Parallelization axes (pick one task per agent)

- By phase: one agent recon, one enumeration, one reporting (sequential handoff via outputs).
- By vuln family (03): one agent per family (xss, injection, access-control, ssrf, …)
  — each reads the shared 01/02 outputs + `app-map.json`, writes its own
  `outputs/vulns/<D>/<class>-leads.json`.
- By target shard: split `live-hosts.txt` across agents (round-robin), same family.

Task envelope (JSON in `tasks/pending/`):

```json
{ "id": "hunt-xss", "agent": "xss", "skill": "xss/reflected-xss",
  "inputs": ["outputs/recon/target.com/live-hosts.txt",
             "outputs/enumeration/target.com/params-all.txt",
             "outputs/enumeration/target.com/app-map.json"],
  "outputs": ["outputs/vulns/target.com/xss-leads.json"],
  "scope": "outputs/program/target-program/scope.json" }
```

## 4. Rate-limit budget across agents

If the program caps at `global_rps: 50` and you run 4 agents, each agent gets
`50 / 4 ≈ 12 rps` (put the per-agent budget in its task envelope; scope-guard's
`rate_limits` are the ceiling). Back off on 429/503, log it in `notes/`.

## 5. Merge & review

1. After agents finish, merge `outputs/` (branches or shared clone).
2. Merge all `*-leads.json` by lead `id` (dedupe; keep highest score/confidence).
3. Run `triage-findings` on the merged set → `triaged-findings.json`.
4. Run `report-write` + `evidence-capture` per confirmed finding.
5. Re-run `session-resume` to produce the session brief for the next round.

## 6. Safety checklist (official programs)

- [ ] Policy loaded via onboarding prompt; `scope.json` has `scope_date`, wildcards, exclusions.
- [ ] `custom_headers` (mandated User-Agent) applied by every agent to every request.
- [ ] Rate budget split and respected; 429/503 → backoff.
- [ ] Forbidden techniques list enforced (no DoS, no social engineering…).
- [ ] Every agent ran `session-resume`; no covered ground re-tested.
- [ ] Secrets redacted in all outputs; evidence minimal (PoC only).
