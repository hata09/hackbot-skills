# hackbot-skills

A model-agnostic repository of **agent skills** for web bug bounty. Each skill is a portable instruction package that can be dropped into any agent framework (Claude Code, Mistral Vibe, DeepSeek, OpenAI, etc.) to help find and validate vulnerabilities in **in-scope, authorized** targets only.

## Philosophy

Skills here are built following the design principles from DEF CON 34 talks ("Recon Hackbots Using Agent Frameworks" — Jason Haddix, "AI Nightmare Hacking at 0 Hour" — Pedro Paniago):

- **Methodology > rigid workflows.** Clear instructions + a sharp goal; let the model reason.
- **Recon is king.** The more relevant context fed to the agent, the sharper the exploitation.
- **Model-agnostic.** No provider lock-in; the skills are plain markdown + optional scripts.
- **Notes are sacred.** Never re-fetch what you already covered; outputs feed the next skill.
- **Split, don't bloat.** When a skill file grows too large, cut it into several focused skills.
- **Obsessive logging.** Every skill must produce durable, machine-readable artifacts (markdown reports, curl commands, structured JSON).

## Repository layout

```
hackbot-skills/
├── README.md                  # This file
├── DESIGN.md                  # Skill design charter (how to author a skill)
├── ROADMAP.md                 # Predefined list of skills by phase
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
└── 04-reporting/              # Findings, PoCs, CVSS, report writing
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

## Usage

Point your agent framework's skills directory at this repo (e.g. `.claude/skills/`, a Vibe project, or your framework's equivalent) and describe the task. Skills activate when their description matches the task.

## Legal

For use **only** on programs with an explicit, active bug bounty policy and strictly within the defined scope. Each session should start with the `00-program-rules` skills to load and enforce scope boundaries.
