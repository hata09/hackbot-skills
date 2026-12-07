# hackbot-skills — Agent Instructions

This repo hosts agent skills for web bug bounty. You are running inside (or against) this repository with the **Vibe CLI**.

## Mandatory first step: scope

Before touching any target, ALWAYS:
1. Load the program's bug bounty policy (URL or file given by the operator).
2. Run/consult the `scope-guard` skill from `00-program-rules/`.
3. Extract and keep in context the in-scope targets, exclusions, and rate limits.
4. REFUSE any action whose target is not explicitly in scope. No exceptions, no "just this once".

## How skills are organized

Skills live in phase folders (`00-program-rules/` → `04-reporting/`), exposed to you via `.agents/skills/` symlinks. Each skill is a directory with a `SKILL.md` (frontmatter: name, description) and optional `reference.md`, `examples.md`, `scripts/`.

## Operating rules for every session

- **Notes are sacred.** After each meaningful action, append to a file in `notes/`: what was tested, what was observed, dead ends. Never re-fetch or re-test something already logged.
- **Outputs are contracts.** Recon/enumeration skills write machine-readable artifacts (JSON/CSV/MD) that later skills consume. Respect the paths and formats defined in each skill.
- **Methodology over rigid scripts.** Follow the skill's steps, but reason about the target; adapt when evidence points elsewhere.
- **Log everything you'd want to refind.** Endpoints, params, responses, ideas.
- **Stay in scope.** Re-check scope before any new technique, domain, or subdomain.

## Session flow

1. `scope-guard` (00) → 2. recon skills (01) → 3. enumeration (02) → 4. vulnerability skills (03, chosen from what recon/enumeration surfaced) → 5. `triage-findings` + `report-write` (04).

Jumping ahead of the flow is allowed only when the operator explicitly asks for a specific skill or vuln class.
