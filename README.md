# hackbot-skills

A model-agnostic repository of **agent skills** for web bug bounty. Each skill is a portable instruction package that can be dropped into any agent framework (Vibe CLI, Claude Code, DeepSeek, etc.) to help find and validate vulnerabilities in **in-scope, authorized** targets only.

## Philosophy

Skills here are built following the design principles from DEF CON 34 talks ("Recon Hackbots Using Agent Frameworks" — Jason Haddix, "AI Nightmare Hacking at 0 Hour" — Pedro Paniago):

- **Methodology > rigid workflows.** Clear instructions + a sharp goal; let the model reason.
- **Recon is king.** The more relevant context fed to the agent, the sharper the exploitation.
- **Model-agnostic.** No provider lock-in; the skills are plain markdown + optional scripts.
- **Notes are sacred.** Never re-fetch what you already covered; outputs feed the next skill.
- **Split, don't bloat.** When a skill file grows too large, cut it into several focused skills.
- **Obsessive logging.** Every skill must produce durable, machine-readable artifacts (markdown reports, curl commands, structured JSON).

## Orchestration & architecture

See [ARCHITECTURE.md](ARCHITECTURE.md) for how this repo plugs into the hackbot's 4-block
architecture (Inputs → Agent Core → Capabilities → loop), and [FLOW.md](FLOW.md) for the
phase DAG an agent follows (00 → 01 → 02 → 03 → 04), the file contracts between phases,
and the lead schema (score / auth_required / confidence) defined in [DESIGN.md](DESIGN.md).

## Repository layout

```
hackbot-skills/
├── README.md                  # This file
├── AGENTS.md                  # Instructions auto-loaded by the Vibe CLI
├── DESIGN.md                  # Skill design charter (how to author a skill)
├── ROADMAP.md                 # Predefined list of skills by phase
├── setup-skills.sh            # One-time: link phase folders into .agents/skills/
├── 00-program-rules/          # Reading, understanding and obeying program scope
├── 01-recon/                  # Passive and active reconnaissance
├── 02-enumeration/            # Subdomains, endpoints, params, tech stack
├── 03-vulnerabilities/        # One folder per OWASP vulnerability family
│   ├── injection/
│   ├── xss/
│   ├── ssrf/
│   ├── access-control/
│   ├── authentication/
│   ├── file-upload/
│   ├── business-logic/
│   ├── config/
│   └── disclosure/
├── 04-reporting/              # Findings, PoCs, CVSS, report writing
└── notes/                     # Session logs (endpoints tested, dead ends)
```

## Skill format

Every skill is a directory containing at minimum a `SKILL.md`:

```
my-skill/
├── SKILL.md        # required — frontmatter (name, description) + instructions
├── reference.md    # optional — deep reference, loaded only when needed
├── examples.md     # optional — usage examples, loaded only when needed
└── scripts/        # optional — helper scripts, executed (not loaded)
```

At runtime the agent scans the skills directory, injects only `name` and `description` into the system prompt, and reads the skill body only when the task matches the description. Write descriptions accordingly: specific, action-oriented, with trigger phrases.

## Setup (Vibe CLI on Linux)

```bash
git clone git@github.com:luqmansmh/hackbot-skills.git
cd hackbot-skills
./setup-skills.sh    # creates .agents/skills/ symlinks (local-only, gitignored)
vibe
```

## Parallel agents

See [RUNBOOK-parallel-agents.md](RUNBOOK-parallel-agents.md) for running several agents
at once on labs or official programs: one repo copy per program, shared-clone vs
per-agent-clone topologies, task envelopes (`tasks/pending|doing|done`), rate-limit
budget split, lead merging by id, and the safety checklist.

## One repo copy per program

This repo is designed to be **cloned once per program** (`git clone hackbot-skills <program-slug>`),
so `notes/` and `outputs/` stay program-specific. At the start of each program, hand the agent
the onboarding prompt `prompts/program-onboarding.md` (fill in policy URL, handle, contact email,
known specifics): it drives `scope-guard` + `policy-summarize` to produce `outputs/program/<slug>/`
— including program-mandated options like a custom `User-Agent`, identifying headers, and
structured rate limits (global / scanner / per-host rps + burst) that every tool run must apply.

## Testing the skills on labs

The library is lab-ready. Before the first run:

1. `./setup-skills.sh` — symlink the phase folders into `.agents/skills/`.
2. Install the tools you need (per-skill `reference.md` files carry the `go install` / `pip` / `apt` commands; Go `>= 1.22` is the common base).
3. Declare the lab as a "program": write `outputs/program/<lab-slug>/scope.json` so `scope-guard` has something to enforce. Minimal lab policy:

```json
{
  "program": "portswigger-academy",
  "policy_url": "local lab",
  "scope_date": "2026-01-01",
  "in_scope": [{ "asset": "127.0.0.1", "type": "host" }, { "asset": "localhost", "type": "host" }],
  "out_of_scope": [],
  "exclusions": [],
  "rate_limits": { "req_per_sec": 100, "note": "local lab, no limit" },
  "forbidden_techniques": [],
  "testing_rules": { "accounts": "lab accounts only" },
  "safe_harbor": "authorized lab",
  "loaded_at": "2026-01-01T00:00:00Z"
}
```

Good first labs: PortSwigger Web Security Academy (per-topic, matches the `03-vulnerabilities` families), DVWA / Juice Shop (local Docker), HackTheBox Sherlocks/starting points. Run one skill at a time per lab, and let `notes/` + `outputs/` accumulate — that is exactly what the output contracts are for.

## Legal

For use **only** on programs with an explicit, active bug bounty policy and strictly within the defined scope. Each session should start with the `00-program-rules` skills to load and enforce scope boundaries.
