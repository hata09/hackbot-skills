# Skill Design Charter

How every skill in `hackbot-skills` is authored, reviewed and refined.

## 1. Skill anatomy

```
<skill-name>/
├── SKILL.md        # required
├── reference.md    # optional — deep dives, loaded on demand
├── examples.md     # optional — concrete usage examples
└── scripts/        # optional — executable helpers (never loaded into context)
```

`SKILL.md` frontmatter:

```markdown
---
name: skill-name
description: One or two sentences. What it does and WHEN to use it,
  including trigger phrases the user's task may contain.
---
```

Body: numbered methodology steps, tool guidance, output format, escalation notes.

## 2. Design questions (answer ALL before writing a skill)

Adapted from Haddix's skill design workflow:

1. **What do we want?** — the exact artifacts/intel the skill must produce.
2. **What are the steps?** — ordered methodology, with decision points, not a rigid script.
3. **What are the most modern tools?** — name the current best-in-class tools; prefer
   those the agent can actually run (CLI, scripts) or emulate.
4. **What are the output formats?** — always durable: markdown report + machine-readable
   (JSON/CSV) + ready-to-run curl/recon commands.
5. **Does this benefit from RAG or other skills' data?** — define inputs from previous
   skills (e.g. consumes `recon-data.json`) and outputs for the next ones.
6. **Is this a vuln category that must be cut down?** — if the skill covers more than
   one distinct bug class, split it.

## 3. Authoring workflow

1. **Ramble session** — talk through the domain out loud (voice mode): assess your own
   understanding, what tools must exist, what knowledge the skill needs.
2. **Mind map** — three branches: *What do we want? / Tools / Output*. (Xmind or any
   mind-mapping tool works.)
3. **Draft** — write `SKILL.md` from the mind map. Keep it under ~500 lines; if it
   bloats, split into multiple skills or push detail into `reference.md`.
4. **Refine & tune** — run the skill on real (authorized) targets, map and analyze the
   agent's chain of thoughts, find opportunities to improve tools/instructions, iterate.

## 4. Hard rules

- **Scope guard:** every skill that touches a target must begin its instructions with a
  scope check against the loaded program rules; refuse out-of-scope actions.
- **Notes:** every run must append to a session log (`notes/` files): endpoints tested,
  responses observed, dead ends. Never refetch covered ground.
- **Model-agnostic:** no provider-specific features; plain markdown + POSIX scripts.
- **Portability:** skills run with nothing more than a shell; document optional tools.
- **Outputs are contracts:** downstream skills depend on the output paths and schemas
  defined here. Change them consciously.
- **Lead schema (all phases):** every lead emitted in a `*-leads.json` or a **Leads**
  section follows this shape, so agents can rank and hand off mechanically:
  ```json
  { "id": "L-001", "title": "...", "source_skill": "subdomain-discovery",
    "host": "api.target.com", "endpoint": "/api/users/{id}",
    "auth_required": "none|user|admin", "score": 0, "confidence": "high|medium|low",
    "why": "one-line rationale", "evidence": "outputs/... ref", "next_skill": "idor-hunt" }
  ```
  Scoring rubric (0-100): `auth_required=none` on a sensitive path +30; admin/debug/legacy
  surface +25; leaked spec/secret +25; unauth 200 where 401/403 expected +20; wildcard or
  third-party leftover +5. `confidence` = how directly the evidence proves it.
- **No bloat:** keep `SKILL.md` lean — operational limit **30-35 lines** (hard split at
  ~500, see threshold below). Past 30-35 lines, move the surplus into `reference.md` /
  `examples.md` (loaded on demand) or into a dedicated **sub-skill** that the main skill
  invokes by name (e.g. `subdomain-discovery` → `subdomain-bruteforce`). Only `name` +
  `description` are injected at discovery time, so the description must carry the
  trigger phrases. Never pad a SKILL.md with tool man-pages or long examples.

## 5. Naming

- lowercase-kebab-case directory and `name`.
- Verb-first or domain-first: `js-analysis`, `scope-guard`, `idor-hunt`, `report-write`.
- Folders prefixed `00-` to `04-` by phase; family folders under `03-vulnerabilities/`.

## 6. Threshold for splitting

Split a skill when ANY of these is true:
- body exceeds ~500 lines or covers > 1 bug class;
- it needs different tools that don't share steps;
- description can't state a single crisp trigger ("use when…").
