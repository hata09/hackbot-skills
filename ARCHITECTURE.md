# ARCHITECTURE — Where this repo plugs into the hackbot

The hackbot is a 4-block system. This repo provides the **Skills** block and the
**output contracts** that the other blocks exchange.

```
 Command Line ──┐  (the task: "analyse the scope of this program")
 AGENTS.md   ───┼──►  AGENT CORE
 Skills scan ───┘   (only name+description injected at startup;
                     SKILL.md body loaded only when the task matches)

 AGENT CORE = LLM (reads, reasons, decides)
            + Orchestration & Task Planning (splits the task, picks which skills
              to load, dispatches actions, interprets results — this is where the
              "refining" loop analyzes the chain of thought to improve skills)

 AGENT CORE ──► CAPABILITIES (the hands):
   ├── Sub-agents      parallel spawns — one per subdomain or per vuln family
   ├── Web fetch       target requests, policy pages
   ├── Shell/Terminal  subfinder, httpx, waymore, ffuf, sqlmap...
   ├── File System     notes/, reports, JSON inventories, outputs/
   ├── External APIs   OSINT sources, platform APIs
   ├── Database        cumulative results store
   └── Code Runner     custom Python/Go scripts from skills
```

## Mapping: architecture block → this repo

| Block | Repo artifact |
|---|---|
| Skills (scan at startup) | `SKILL.md` frontmatter `name` + `description` with trigger phrases — that's all the core sees until a match |
| Skills (body, on match) | `SKILL.md` methodology + `reference.md` / `examples.md` (loaded on demand, anti-bloat rule in DESIGN.md) |
| Sub-skill delegation | sub-skills invoked by name from parents (`subdomain-bruteforce`, `jwt-attacks`, `cache-attacks`, `race-conditions`, `evidence-capture`, ...) |
| Orchestration plan | `FLOW.md` (phase DAG 00→04) + per-skill **Inputs**/**Outputs** lines |
| Scope enforcement at result-return | `00-program-rules/scope-guard` → `outputs/program/<slug>/scope.json` (wildcards, exclusions, custom_headers, rate_limits) checked by every skill |
| File System capability | `notes/session-<date>.md` (append-only), `outputs/{program,recon,enumeration,vulns,report}/...` contracts |
| Shell / Code Runner | tool install+usage in each `reference.md`; `examples.md` runnable commands |
| External APIs / Web fetch | OSINT sources, archive APIs (wayback/Common Crawl/OTX), platform policy pages — recon skills |
| Final output | `04-reporting`: `report.md` + `evidence/` (request/response MD + screenshots) + `flow.md` ASCII graph per finding |

## The full loop, one line per step

1. You launch a command → it enters with the injected context (root AGENTS.md) and the skills index.
2. The LLM reads the task; the orchestrator plans and loads the matching `SKILL.md`(s).
3. The skill supplies methodology + tools; the core dispatches execution to capabilities (shell, fetch, sub-agents in parallel).
4. Results return to the core: checked against `scope-guard`, logged in `notes/`, then either loop (new plan) or produce the output (MD report + curl + leads).
5. Outputs become the next skill's inputs (recon → enumeration → vulnerabilities → reporting) via the file contracts in `FLOW.md`.
