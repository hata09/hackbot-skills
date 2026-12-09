# MAP — Repo orientation (read this first)

```
hackbot-skills/
├── README.md                  # philosophy, layout, skill format, setup, labs, legal
├── AGENTS.md                  # session rules (scope first, notes sacred, outputs are contracts)
├── DESIGN.md                  # skill charter: anatomy, 3-pillar design questions, hard rules
│                              #   (scope guard, no-bloat, lead schema), naming, split threshold
├── ARCHITECTURE.md            # how the repo plugs into the hackbot (Inputs → Core → Capabilities)
├── FLOW.md                    # phase DAG 00→04, file contracts, orchestration rules, context sharing
├── ROADMAP.md                 # all skills by phase with status
├── MAP.md                     # this file
├── setup-skills.sh            # symlink phases into .agents/skills/ (Vibe discovery)
├── RUNBOOK-parallel-agents.md # harness choice, parallel agents, lab quickstart, prereqs, permissions
├── prompts/                   # onboarding + ready-made hunt prompts
│   ├── program-onboarding.md  # fill & hand to the agent at each new program
│   └── lab-juiceshop-hunt.md  # end-to-end lab hunt prompt
├── agents/                    # adaptable sub-agent definitions (model = placeholder)
├── 00-program-rules/          # scope-guard, policy-summarize, session-resume (+ RESOURCES.md)
├── 01-recon/                  # passive-recon, subdomain-discovery(+bruteforce), historical-recon(+deep-mine),
│                              # js-analysis(+secret-hunt), tech-fingerprint, recon-loop (+ RESOURCES.md)
├── 02-enumeration/            # app-mapping, content-discovery, param-mining(+fuzzing), api-enumeration(+spec-hunt),
│                              # port-surface (+ RESOURCES.md)
├── 03-vulnerabilities/        # 9 OWASP families, 12 skills + jwt-attacks/race-conditions/cache-attacks,
│                              # per-family RESOURCES.md
├── 04-reporting/              # triage-findings, report-write, evidence-capture (+ RESOURCES.md)
└── notes/                     # session logs (append-only)
```

**Where to look for what**: skill anatomy & rules → DESIGN.md · pipeline & contracts →
FLOW.md · multi-agent/multi-model setup → RUNBOOK-parallel-agents.md · sub-agent roles →
agents/ · per-family tools & writeups → `<phase>/<family>/RESOURCES.md` (loaded on demand
via each skill's reference.md) · lead format → DESIGN.md (lead schema).

**Runtime contract**: `outputs/program/<slug>/{scope.json,checklist.json}` →
`outputs/recon|enumeration|vulns|report/<target>/…` + `notes/session-<date>.md`.
